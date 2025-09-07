defmodule Gemini do
  require Instructor

  defmodule User do
    use Ecto.Schema
    use Instructor

    @derive {Jason.Encoder, only: [:username, :email, :role, :teams]}

    @llm_doc """
    A user on GitHub with a username, email, role and teams.
    """

    # We use embedded_schema since this struct won't be mapped to a database table.
    @primary_key false
    embedded_schema do
      field(:username, :string)
      field(:email, :string)
      field(:role, :string)
      field(:teams, {:array, :string})
    end
  end

  def parseIssue(issue_body) do
    api_key = System.get_env("GEMINI_KEY")

    config = [
      api_key: api_key,
      adapter: Instructor.Adapters.Gemini
    ]

    case Instructor.chat_completion(
           [
             model: "gemini-2.5-flash-preview-05-20",
             mode: :json_schema,
             response_model: User,
             messages: [
               %{
                 role: "user",
                 content: """
                 Extract the following fields from the provided text: username, email,
                 role (role can only be one of the following: direct_member and admin. if no role is mentioned return direct_member)
                 and team (team can only be one of the following: Reviewers, Developers, Platform, Testers.
                 Team can be a list of these values. If you can't extract a team return an empty list).
                 If a field is missing, return an empty string.

                 Text:  #{issue_body}
                 """
               }
             ]
           ],
           config
         ) do
      {:ok, parsed_data} ->
        IO.inspect(parsed_data)
        {:ok, parsed_data}

      # IO.puts("Success! Parsed data:")
      # IO.inspect(parsed_data)

      {:error, reason} ->
        {:error, reason}
        # IO.puts("Request error: #{reason}")
        # IO.inspect(reason)
    end
  end
end
