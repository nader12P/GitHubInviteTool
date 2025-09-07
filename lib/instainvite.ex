defmodule Instainvite do
  use Application

  def start(_type, _args) do
    issue_body = System.get_env("ISSUE_BODY")
    mode = System.get_env("INV_MODE")

    {:ok, _} = Finch.start_link(name: GitHubAPI)

    case mode do
      "create_pr" ->
        {:ok, user_info} = Gemini.parseIssue(issue_body)
        response = GitHubApi.invitePR(user_info)
        IO.inspect(response)

      "invite_user" ->
        response = GitHubApi.invite()
        IO.inspect(response)
    end

    :init.stop()
    Supervisor.start_link([], strategy: :one_for_one)
  end
end
