defmodule TodoAppWeb.UserJSON do
  alias TodoApp.Accounts.User

  @doc """
  Renders a single user with token.
  This is the response format for registration and login.
  """
  def show(%{user: user, token: token}) do
    %{
      data: %{
        user: data(user),
        token: token
      }
    }
  end

  @doc """
  Renders user data.
  """
  defp data(%User{} = user) do
    %{
      id: user.id,
      email: user.email,
      confirmed_at: user.confirmed_at,
      inserted_at: user.inserted_at
    }
  end
end
