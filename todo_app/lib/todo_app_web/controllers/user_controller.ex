defmodule TodoAppWeb.UserController do
  use TodoAppWeb, :controller

  alias TodoApp.Accounts
  alias TodoApp.Accounts.User

  action_fallback TodoAppWeb.FallbackController

  @doc """
  Register a new user.

  Accepts email and password, creates the user, generates an API token,
  and returns the user with token. Demonstrates functional error handling
  with pattern matching on {:ok, user} and {:error, changeset}.
  """
  def register(conn, %{"user" => user_params}) do
    with {:ok, %User{} = user} <- Accounts.register_user(user_params) do
      token = Accounts.generate_user_api_token(user)

      conn
      |> put_status(:created)
      |> render(:show, user: user, token: token)
    end
  end

  @doc """
  Login an existing user.

  Validates credentials, generates a new API token, and returns user with token.
  Pattern matches on nil to return proper error if credentials are invalid.
  """
  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.get_user_by_email_and_password(email, password) do
      %User{} = user ->
        token = Accounts.generate_user_api_token(user)

        conn
        |> put_status(:ok)
        |> render(:show, user: user, token: token)

      nil ->
        conn
        |> put_status(:unauthorized)
        |> put_view(json: TodoAppWeb.ErrorJSON)
        |> render(:"401", message: "Invalid email or password")
    end
  end
end
