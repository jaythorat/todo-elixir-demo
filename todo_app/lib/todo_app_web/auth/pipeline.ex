defmodule TodoAppWeb.Auth.Pipeline do
  @moduledoc """
  Authentication pipeline for API endpoints.

  Extracts and verifies Bearer tokens from the Authorization header.
  Assigns the authenticated user to conn.assigns.current_user.

  This demonstrates functional programming with pattern matching
  and the plug architecture in Phoenix.
  """

  import Plug.Conn
  import Phoenix.Controller
  alias TodoApp.Accounts

  @doc """
  Initialize the plug with options.
  """
  def init(opts), do: opts

  @doc """
  Main plug function that authenticates the request.

  Pattern matches on the Authorization header to extract the token,
  then verifies it and assigns the user. Returns 401 if authentication fails.
  """
  def call(conn, _opts) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         %Accounts.User{} = user <- Accounts.get_user_by_api_token(token) do
      assign(conn, :current_user, user)
    else
      _ ->
        conn
        |> put_status(:unauthorized)
        |> put_view(json: TodoAppWeb.ErrorJSON)
        |> render(:"401")
        |> halt()
    end
  end

  @doc """
  Helper to require authentication in a controller action.
  Can be used with plug in controllers.
  """
  def authenticate_user(conn, _opts) do
    if Map.has_key?(conn.assigns, :current_user) do
      conn
    else
      conn
      |> put_status(:unauthorized)
      |> put_view(json: TodoAppWeb.ErrorJSON)
      |> render(:"401")
      |> halt()
    end
  end
end
