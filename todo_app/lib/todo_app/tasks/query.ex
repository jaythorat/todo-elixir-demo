defmodule TodoApp.Tasks.Query do
  @moduledoc """
  Query composition module for Tasks.

  This module showcases Elixir's functional programming paradigm with
  composable query functions. Each function takes a query and returns
  a modified query, allowing elegant composition with the pipe operator.

  Example:
      Task
      |> Query.by_user(user)
      |> Query.not_archived()
      |> Query.by_status(:pending)
      |> Query.order_by_due_date()
      |> Repo.all()

  This approach separates query logic from business logic and makes
  complex queries readable and maintainable.
  """

  import Ecto.Query, warn: false
  alias TodoApp.Tasks.Task

  @doc """
  Filter tasks by user.
  Essential for ensuring users only see their own tasks.
  """
  def by_user(query \\ Task, user_id) do
    from t in query,
      where: t.user_id == ^user_id
  end

  @doc """
  Filter tasks by status.
  Pattern matches on the status atom to ensure type safety.
  """
  def by_status(query, status) when status in [:pending, :in_progress, :completed, :cancelled] do
    from t in query,
      where: t.status == ^status
  end

  @doc """
  Filter tasks by priority.
  """
  def by_priority(query, priority) when priority in [:low, :medium, :high] do
    from t in query,
      where: t.priority == ^priority
  end

  @doc """
  Filter tasks by category.
  """
  def by_category(query, category) when category in [:work, :personal, :shopping, :health, :other] do
    from t in query,
      where: t.category == ^category
  end

  @doc """
  Exclude archived tasks.
  Returns only active (non-archived) tasks.
  """
  def not_archived(query) do
    from t in query,
      where: is_nil(t.archived_at)
  end

  @doc """
  Include only archived tasks.
  """
  def archived_only(query) do
    from t in query,
      where: not is_nil(t.archived_at)
  end

  @doc """
  Search tasks by title or description.
  Uses ILIKE for case-insensitive pattern matching.
  """
  def search(query, search_term) when is_binary(search_term) and search_term != "" do
    pattern = "%#{search_term}%"

    from t in query,
      where: ilike(t.title, ^pattern) or ilike(t.description, ^pattern)
  end

  def search(query, _), do: query

  @doc """
  Filter tasks with due dates before a given date.
  Useful for finding overdue tasks.
  """
  def due_before(query, date) do
    from t in query,
      where: t.due_date < ^date
  end

  @doc """
  Filter tasks with due dates on or before today.
  Returns tasks that are due now or overdue.
  """
  def due_today_or_past(query) do
    today = Date.utc_today()

    from t in query,
      where: not is_nil(t.due_date) and t.due_date <= ^today
  end

  @doc """
  Order tasks by due date (ascending - earliest first).
  Nulls last ensures tasks without due dates appear at the end.
  """
  def order_by_due_date(query, direction \\ :asc) do
    from t in query,
      order_by: [{^direction, t.due_date}],
      order_by: [desc: t.inserted_at]
  end

  @doc """
  Order tasks by priority (high to low).
  """
  def order_by_priority(query) do
    from t in query,
      order_by: [
        fragment(
          "CASE ? WHEN 'high' THEN 1 WHEN 'medium' THEN 2 WHEN 'low' THEN 3 END",
          t.priority
        )
      ]
  end

  @doc """
  Order tasks by creation date (newest first).
  """
  def order_by_recent(query) do
    from t in query,
      order_by: [desc: t.inserted_at]
  end

  @doc """
  Apply pagination to query.
  Returns a subset of results based on page and page_size.
  """
  def paginate(query, page, page_size) do
    offset = (page - 1) * page_size

    from t in query,
      limit: ^page_size,
      offset: ^offset
  end

  @doc """
  Count total tasks matching the query.
  Used for pagination metadata.
  """
  def count(query) do
    from t in query,
      select: count(t.id)
  end
end
