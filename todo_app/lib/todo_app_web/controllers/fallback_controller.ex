defmodule TodoAppWeb.FallbackController do
  @moduledoc """
  Fallback controller for handling errors from other controllers.

  This demonstrates Elixir's pattern matching and Phoenix's action_fallback
  feature for clean error handling. When a controller action returns an error
  tuple, it's automatically routed here for consistent error responses.
  """

  use TodoAppWeb, :controller

  @doc """
  Handle changeset validation errors (422 Unprocessable Entity).
  Pattern matches on Ecto.Changeset to extract validation errors.
  """
  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TodoAppWeb.ChangesetJSON)
    |> render(:error, changeset: changeset)
  end

  @doc """
  Handle not found errors (404).
  """
  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: TodoAppWeb.ErrorJSON)
    |> render(:"404")
  end

  @doc """
  Handle unauthorized errors (403).
  """
  def call(conn, {:error, :unauthorized}) do
    conn
    |> put_status(:forbidden)
    |> put_view(json: TodoAppWeb.ErrorJSON)
    |> render(:"403")
  end

  @doc """
  Handle bad request errors (400).
  """
  def call(conn, {:error, :bad_request}) do
    conn
    |> put_status(:bad_request)
    |> put_view(json: TodoAppWeb.ErrorJSON)
    |> render(:"400")
  end
end
