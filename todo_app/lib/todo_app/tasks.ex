defmodule TodoApp.Tasks do
  @moduledoc """
  The Tasks context.

  This context provides the public API for task management operations.
  It demonstrates Elixir's functional approach with pattern matching,
  tagged tuples for error handling, and composable queries.

  All functions ensure data is scoped to the authenticated user,
  showcasing security by design in functional programming.
  """

  import Ecto.Query, warn: false
  alias TodoApp.Repo
  alias TodoApp.Tasks.{Task, Query}

  @default_page_size 20

  @doc """
  Returns the list of tasks for a user with optional filters and pagination.

  ## Options
    * `:page` - Page number (default: 1)
    * `:page_size` - Items per page (default: 20)
    * `:status` - Filter by status
    * `:priority` - Filter by priority
    * `:category` - Filter by category
    * `:search` - Search in title and description
    * `:include_archived` - Include archived tasks (default: false)

  Returns a map with pagination metadata:
    %{
      entries: [%Task{}],
      page: 1,
      page_size: 20,
      total_entries: 45,
      total_pages: 3
    }

  ## Examples

      iex> list_tasks(user_id, %{page: 1, status: :pending})
      %{entries: [...], page: 1, ...}

  """
  def list_tasks(user_id, opts \\ %{}) do
    page = Map.get(opts, :page, 1)
    page_size = Map.get(opts, :page_size, @default_page_size)

    # Build base query with composable filters
    # This showcases functional composition with the pipe operator
    base_query =
      Task
      |> Query.by_user(user_id)
      |> apply_filter(:status, opts)
      |> apply_filter(:priority, opts)
      |> apply_filter(:category, opts)
      |> apply_filter(:search, opts)
      |> apply_archived_filter(opts)

    # Get total count for pagination (without ordering)
    total_entries = Repo.one(Query.count(base_query))
    total_pages = ceil(total_entries / page_size)

    # Get paginated results with ordering
    entries =
      base_query
      |> Query.order_by_recent()
      |> Query.paginate(page, page_size)
      |> Repo.all()

    %{
      entries: entries,
      page: page,
      page_size: page_size,
      total_entries: total_entries,
      total_pages: total_pages
    }
  end

  @doc """
  Gets a single task for a user.

  Returns {:ok, task} if found, {:error, :not_found} if not found
  or doesn't belong to the user (security by design).

  ## Examples

      iex> get_task(user_id, task_id)
      {:ok, %Task{}}

      iex> get_task(user_id, "invalid-id")
      {:error, :not_found}

  """
  def get_task(user_id, id) do
    case Repo.get_by(Task, id: id, user_id: user_id) do
      nil -> {:error, :not_found}
      task -> {:ok, task}
    end
  end

  @doc """
  Gets a single task, raising if not found.
  Used internally when we're certain the task exists.
  """
  def get_task!(user_id, id) do
    Repo.get_by!(Task, id: id, user_id: user_id)
  end

  @doc """
  Creates a task for a user.

  Pattern matches on the result to return tagged tuples.

  ## Examples

      iex> create_task(user_id, %{title: "Buy groceries"})
      {:ok, %Task{}}

      iex> create_task(user_id, %{title: ""})
      {:error, %Ecto.Changeset{}}

  """
  def create_task(user_id, attrs) do
    attrs_with_user = Map.put(attrs, "user_id", user_id)

    %Task{}
    |> Task.changeset(attrs_with_user)
    |> Repo.insert()
    |> broadcast_change(:task_created)
  end

  @doc """
  Updates a task.

  Verifies the task belongs to the user before updating.

  ## Examples

      iex> update_task(user_id, task, %{title: "New title"})
      {:ok, %Task{}}

      iex> update_task(user_id, task, %{title: nil})
      {:error, %Ecto.Changeset{}}

  """
  def update_task(user_id, %Task{user_id: task_user_id} = task, attrs) do
    if task_user_id == user_id do
      task
      |> Task.changeset(attrs)
      |> Repo.update()
      |> broadcast_change(:task_updated)
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Marks a task as done (completed status).

  Specialized function demonstrating domain-specific operations.
  """
  def mark_as_done(user_id, %Task{user_id: task_user_id} = task) do
    if task_user_id == user_id do
      task
      |> Task.mark_done_changeset()
      |> Repo.update()
      |> broadcast_change(:task_completed)
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Marks a task as in progress.
  """
  def mark_as_in_progress(user_id, %Task{user_id: task_user_id} = task) do
    if task_user_id == user_id do
      task
      |> Task.mark_in_progress_changeset()
      |> Repo.update()
      |> broadcast_change(:task_updated)
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Archives a task (soft delete).

  Sets archived_at timestamp instead of deleting from database.
  Demonstrates soft delete pattern.
  """
  def archive_task(user_id, %Task{user_id: task_user_id} = task) do
    if task_user_id == user_id do
      task
      |> Task.archive_changeset()
      |> Repo.update()
      |> broadcast_change(:task_archived)
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Deletes a task (hard delete).

  Permanently removes the task from the database.
  """
  def delete_task(user_id, %Task{user_id: task_user_id} = task) do
    if task_user_id == user_id do
      Repo.delete(task)
      |> broadcast_change(:task_deleted)
    else
      {:error, :unauthorized}
    end
  end

  @doc """
  Returns statistics about user's tasks.

  Demonstrates aggregation queries and pattern matching.

  ## Examples

      iex> get_statistics(user_id)
      %{
        total: 10,
        pending: 5,
        in_progress: 2,
        completed: 3,
        cancelled: 0,
        archived: 2,
        overdue: 1
      }

  """
  def get_statistics(user_id) do
    base_query = Query.by_user(Task, user_id)

    # Count by status using composable queries
    total = Repo.one(Query.count(base_query))

    pending =
      base_query
      |> Query.by_status(:pending)
      |> Query.not_archived()
      |> Query.count()
      |> Repo.one()

    in_progress =
      base_query
      |> Query.by_status(:in_progress)
      |> Query.not_archived()
      |> Query.count()
      |> Repo.one()

    completed =
      base_query
      |> Query.by_status(:completed)
      |> Query.not_archived()
      |> Query.count()
      |> Repo.one()

    cancelled =
      base_query
      |> Query.by_status(:cancelled)
      |> Query.not_archived()
      |> Query.count()
      |> Repo.one()

    archived =
      base_query
      |> Query.archived_only()
      |> Query.count()
      |> Repo.one()

    overdue =
      base_query
      |> Query.not_archived()
      |> Query.by_status(:pending)
      |> Query.due_today_or_past()
      |> Query.count()
      |> Repo.one()

    completion_rate = if total > 0 do
      Float.round(completed / total * 100, 1)
    else
      nil
    end

    %{
      total_tasks: total,
      pending_tasks: pending,
      in_progress_tasks: in_progress,
      completed_tasks: completed,
      cancelled_tasks: cancelled,
      archived_tasks: archived,
      overdue_tasks: overdue,
      completion_rate: completion_rate
    }
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking task changes.

  Useful for form rendering and validation preview.
  """
  def change_task(%Task{} = task, attrs \\ %{}) do
    Task.changeset(task, attrs)
  end

  # Private helper functions

  defp apply_filter(query, :status, %{status: status}) when not is_nil(status) do
    Query.by_status(query, String.to_existing_atom(status))
  end

  defp apply_filter(query, :priority, %{priority: priority}) when not is_nil(priority) do
    Query.by_priority(query, String.to_existing_atom(priority))
  end

  defp apply_filter(query, :category, %{category: category}) when not is_nil(category) do
    Query.by_category(query, String.to_existing_atom(category))
  end

  defp apply_filter(query, :search, %{search: search}) when not is_nil(search) do
    Query.search(query, search)
  end

  defp apply_filter(query, _, _), do: query

  defp apply_archived_filter(query, %{include_archived: true}), do: query
  defp apply_archived_filter(query, _), do: Query.not_archived(query)

  # Broadcasting for real-time updates (will be implemented with Phoenix Channels)
  defp broadcast_change({:ok, task} = result, event) do
    Phoenix.PubSub.broadcast(
      TodoApp.PubSub,
      "tasks:#{task.user_id}",
      {event, task}
    )

    result
  end

  defp broadcast_change(error, _event), do: error
end
