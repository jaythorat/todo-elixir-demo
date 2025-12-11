defmodule TodoAppWeb.UserSocket do
  use Phoenix.Socket

  @moduledoc """
  Socket for authenticated WebSocket connections.

  Authenticates users via API tokens passed in connection params.
  Demonstrates Elixir's pattern matching for authentication and
  assigns current_user to socket for authorization in channels.
  """

  # Channels
  channel "tasks:*", TodoAppWeb.TaskChannel

  @impl true
  def connect(%{"token" => token}, socket, _connect_info) do
    case TodoApp.Accounts.get_user_by_api_token(token) do
      %TodoApp.Accounts.User{} = user ->
        {:ok, assign(socket, :current_user, user)}

      nil ->
        :error
    end
  end

  def connect(_params, _socket, _connect_info), do: :error

  @impl true
  def id(socket), do: "user_socket:#{socket.assigns.current_user.id}"
end
