defmodule GitHubApi do
  # @owner "nader12P"
  @org "InstaBugChallenge"
  @repo "InstaInvite"
  # @repo "Invites"
  @branch_name "main"

  def invite() do
    token = System.get_env("GH_TOKEN")
    sendInvite(@org, token)
  end

  def invitePR(user_info) do
    user_branch = Map.get(user_info, :username)
    token = System.get_env("GH_TOKEN")
    # {:ok, sha} = getSHA(@owner, @repo, @branch_name, token)

    with {:ok, sha} <- getSHA(@org, @repo, @branch_name, token),
         {:ok, _} <- createBranch(@org, @repo, user_branch, sha, token),
         {:ok, _} <- createFile(@org, @repo, user_branch, user_info, token),
         {:ok, msg} <- createPR(@org, @repo, user_branch, token) do
      {:ok, msg}
    else
      {:error, reason} ->
        {:error, "GitHub operation failed: #{reason}"}
    end
  end

  def getSHA(owner, repo, branch_name, token) do
    url = "https://api.github.com/repos/#{owner}/#{repo}/branches/#{branch_name}"

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"}
    ]

    Finch.build(:get, url, headers)
    |> Finch.request(GitHubAPI)
    |> case do
      {:ok, %{status: 200, body: body}} ->
        response = Jason.decode!(body)
        {:ok, Map.get(response, "commit")["sha"]}

      {:ok, %{status: status, body: body}} ->
        {:error, "Failed to get branch SHA. Status: #{status}, Body: #{body}"}

      {:error, reason} ->
        {:error, "Finch request failed: #{inspect(reason)}"}
    end
  end

  def createBranch(owner, repo, branch_name, sha, token) do
    url = "https://api.github.com/repos/#{owner}/#{repo}/git/refs"

    body = %{
      "ref" => "refs/heads/#{branch_name}",
      "sha" => sha
    }

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"},
      {"Content-Type", "application/json"}
    ]

    Finch.build(:post, url, headers, Jason.encode!(body))
    |> Finch.request(GitHubAPI)
    |> case do
      {:ok, %{status: 201, body: body}} ->
        {:ok, "Created branch #{branch_name} successfully.\n #{body}"}

      {:ok, %{status: status, body: body}} ->
        {:error, "Failed to create branch. Status: #{status}, Body: #{body}"}

      {:error, reason} ->
        {:error, "Finch request failed: #{inspect(reason)}"}
    end
  end

  def createFile(owner, repo, branch_name, content, token) do
    file_path = "invites/#{branch_name}"
    url = "https://api.github.com/repos/#{owner}/#{repo}/contents/#{file_path}"

    encoded_content =
      content
      |> Jason.encode!()
      |> Base.encode64()

    body = %{
      "message" => "Inviting #{file_path}",
      "content" => encoded_content,
      "branch" => branch_name
    }

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"},
      {"Content-Type", "application/json"}
    ]

    Finch.build(:put, url, headers, Jason.encode!(body))
    |> Finch.request(GitHubAPI)
    |> case do
      {:ok, %{status: 201, body: body}} ->
        {:ok, Jason.decode!(body)}

      {:ok, %{status: status, body: body}} ->
        {:error, "Failed to create file. Status: #{status}, Body: #{body}"}

      {:error, reason} ->
        {:error, "Finch request failed: #{inspect(reason)}"}
    end
  end

  def createPR(owner, repo, user_branch, token) do
    url = "https://api.github.com/repos/#{owner}/#{repo}/pulls"

    body = %{
      "title" => "#{user_branch}",
      "head" => user_branch,
      "base" => "main"
    }

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"},
      {"Content-Type", "application/json"}
    ]

    Finch.build(:post, url, headers, JSON.encode!(body))
    |> Finch.request(GitHubAPI)
    |> case do
      {:ok, %{status: 201, body: body}} ->
        {:ok, Jason.decode!(body)}

      {:ok, %{status: status, body: body}} ->
        {:error, "Failed to create pull request. Status: #{status}, Body: #{body}"}

      {:error, reason} ->
        {:error, "Finch request failed: #{inspect(reason)}"}
    end
  end

  def sendInvite(org, token) do
    url = "https://api.github.com/orgs/#{org}/invitations"

    email = System.get_env("INV_EMAIL")
    username = System.get_env("INV_USERNAME")
    role = System.get_env("INV_ROLE")
    teams = System.get_env("INV_TEAM")

    team_list =
      if teams in [nil, ""] do
        []
      else
        String.split(teams, ",")
      end


    # Map over the team list to get all team IDs.
    team_ids =
      Enum.map(team_list, fn team_name ->
        {:ok, team_id} = getTeamID(org, team_name, token)
          team_id
      end)

    body =
      cond do
        email not in [nil, ""] ->
          %{
            "email" => "#{email}",
            "role" => "#{role}"
          }

        username not in [nil, ""] ->
          {:ok, user_id} = getUserID(username, token)

          %{
            "invitee_id" => user_id,
            "role" => "#{role}"
          }
      end

      body =
        if length(team_ids) > 0 do
          Map.put(body, "team_ids", team_ids)
        else
          body
        end

    IO.inspect(body)

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"},
      {"Content-Type", "application/json"}
    ]

    try do
      Finch.build(:post, url, headers, Jason.encode!(body))
      |> Finch.request(GitHubAPI)
      |> case do
        {:ok, %{status: 201, body: body}} ->
          {:ok, Jason.decode!(body)}

        {:ok, %{status: status, body: body}} ->
          {:error, "Failed to invite user. Status: #{status}, Body: #{body}"}

        {:error, reason} ->
          {:error, "Finch request failed: #{inspect(reason)}"}
      end
    rescue
      e ->
        {:error, "An unexpected error occurred while getting user ID: #{inspect(e)}"}
    end
  end

  defp getUserID(username, token) do
    url = "https://api.github.com/users/#{username}"

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"}
    ]

    try do
      Finch.build(:get, url, headers, "")
      |> Finch.request(GitHubAPI)
      |> case do
        {:ok, %{status: 200, body: body}} ->
          response = Jason.decode!(body)
          {:ok, Map.get(response, "id")}

        {:ok, %{status: 404, body: _}} ->
          {:error, "User not found."}

        {:ok, %{status: status, body: body}} ->
          {:error, "Failed to get user ID. Status: #{status}, Body: #{body}"}

        {:error, reason} ->
          {:error, "Finch request failed: #{inspect(reason)}"}
      end
    rescue
      e ->
        {:error, "An unexpected error occurred while getting user ID: #{inspect(e)}"}
    end
  end

  defp getTeamID(org, team, token) do
    url = "https://api.github.com/orgs/#{org}/teams/#{team}"

    headers = [
      {"Authorization", "token #{token}"},
      {"Accept", "application/vnd.github.v3+json"}
    ]

    try do
      Finch.build(:get, url, headers, "")
      |> Finch.request(GitHubAPI)
      |> case do
        {:ok, %{status: 200, body: body}} ->
          response = Jason.decode!(body)
          {:ok, Map.get(response, "id")}

        {:ok, %{status: 404, body: _}} ->
          {:error, "Team not found."}

        {:ok, %{status: status, body: body}} ->
          {:error, "Failed to get team ID. Status: #{status}, Body: #{body}"}

        {:error, reason} ->
          {:error, "Finch request failed: #{inspect(reason)}"}
      end
    rescue
      e ->
        {:error, "An unexpected error occurred while getting team ID: #{inspect(e)}"}
    end
  end
end
