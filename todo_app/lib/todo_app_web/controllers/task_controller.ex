defmodule TodoAppWeb.TaskController do
  use TodoAppWeb, :controller

  alias TodoApp.Tasks
  alias TodoApp.Tasks.Task

  action_fallback TodoAppWeb.FallbackController

  @doc """
  Lists all tasks for the authenticated user with pagination and filters.

  Query parameters:
  - page: Page number (default: 1)
  - page_size: Items per page (default: 20)
  - status: Filter by status (pending, in_progress, completed, cancelled)
  - priority: Filter by priority (low, medium, high)
  - category: Filter by category (work, personal, shopping, health, other)
  - search: Search in title and description
  - include_archived: Include archived tasks (default: false)

  Demonstrates pattern matching on conn.assigns to get current_user
  set by the authentication pipeline.
  """
  def index(conn, params) do
    user_id = conn.assigns.current_user.id

    # Convert string params to proper types for filters
    opts = %{
      page: String.to_integer(params["page"] || "1"),
      page_size: String.to_integer(params["page_size"] || "20"),
      status: params["status"],
      priority: params["priority"],
      category: params["category"],
      search: params["search"],
      include_archived: params["include_archived"] == "true"
    }

    pagination = Tasks.list_tasks(user_id, opts)

    render(conn, :index, pagination: pagination)
  end

  @doc """
  Shows a single task.
  Pattern matches on {:ok, task} from Tasks.get_task/2.
  """
  def show(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id) do
      render(conn, :show, task: task)
    end
  end

  @doc """
  Creates a new task.
  Demonstrates the 'with' construct for happy path programming.
  """
  def create(conn, %{"task" => task_params}) do
    user_id = conn.assigns.current_user.id

    with {:ok, %Task{} = task} <- Tasks.create_task(user_id, task_params) do
      conn
      |> put_status(:created)
      |> render(:show, task: task)
    end
  end

  @doc """
  Updates an existing task.
  """
  def update(conn, %{"id" => id, "task" => task_params}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id),
         {:ok, %Task{} = updated_task} <- Tasks.update_task(user_id, task, task_params) do
      render(conn, :show, task: updated_task)
    end
  end

  @doc """
  Marks a task as done (completed status).
  Specialized endpoint for domain-specific action.
  """
  def mark_done(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id),
         {:ok, %Task{} = updated_task} <- Tasks.mark_as_done(user_id, task) do
      render(conn, :show, task: updated_task)
    end
  end

  @doc """
  Marks a task as in progress.
  """
  def mark_in_progress(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id),
         {:ok, %Task{} = updated_task} <- Tasks.mark_as_in_progress(user_id, task) do
      render(conn, :show, task: updated_task)
    end
  end

  @doc """
  Archives a task (soft delete).
  """
  def archive(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id),
         {:ok, %Task{} = archived_task} <- Tasks.archive_task(user_id, task) do
      render(conn, :show, task: archived_task)
    end
  end

  @doc """
  Deletes a task (hard delete).
  """
  def delete(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user.id

    with {:ok, task} <- Tasks.get_task(user_id, id),
         {:ok, %Task{}} <- Tasks.delete_task(user_id, task) do
      send_resp(conn, :no_content, "")
    end
  end

  @doc """
  Returns statistics about user's tasks.
  Demonstrates aggregation and analytics endpoints.
  """
  def statistics(conn, _params) do
    user_id = conn.assigns.current_user.id
    stats = Tasks.get_statistics(user_id)

    render(conn, :statistics, statistics: stats)
  end
end
