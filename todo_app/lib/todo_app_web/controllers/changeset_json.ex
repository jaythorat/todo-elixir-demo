defmodule TodoAppWeb.ChangesetJSON do
  @moduledoc """
  JSON view for rendering Ecto.Changeset errors.

  Transforms changeset validation errors into a JSON-friendly format.
  """

  @doc """
  Renders changeset errors.
  """
  def error(%{changeset: changeset}) do
    %{errors: translate_errors(changeset)}
  end

  @doc """
  Translates changeset errors into a map of field => [errors].

  Demonstrates functional programming with Enum functions and
  pattern matching to transform data structures.
  """
  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
