defmodule TodoAppWeb.TaskJSON do
  alias TodoApp.Tasks.Task

  @moduledoc """
  JSON view for tasks.

  Pure functions that transform task data into JSON-serializable maps.
  Demonstrates Elixir's approach to view rendering as simple data transformation.
  """

  @doc """
  Renders a list of tasks with pagination metadata.
  """
  def index(%{pagination: pagination}) do
    %{
      data: for(task <- pagination.entries, do: data(task)),
      meta: %{
        page: pagination.page,
        page_size: pagination.page_size,
        total_entries: pagination.total_entries,
        total_pages: pagination.total_pages
      }
    }
  end

  @doc """
  Renders a single task.
  """
  def show(%{task: task}) do
    %{data: data(task)}
  end

  @doc """
  Renders task statistics.
  """
  def statistics(%{statistics: stats}) do
    %{data: stats}
  end

  @doc """
  Transforms a task struct into a JSON-serializable map.

  Demonstrates selective field exposure and data formatting.
  Pattern matches on Task struct for type safety.
  """
  def data(%Task{} = task) do
    %{
      id: task.id,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      category: task.category,
      due_date: task.due_date,
      archived_at: task.archived_at,
      inserted_at: task.inserted_at,
      updated_at: task.updated_at,
      # Computed fields
      is_overdue: is_overdue?(task),
      is_archived: !is_nil(task.archived_at)
    }
  end

  # Private helper functions

  defp is_overdue?(%Task{due_date: nil}), do: false
  defp is_overdue?(%Task{archived_at: archived}) when not is_nil(archived), do: false
  defp is_overdue?(%Task{status: :completed}), do: false
  defp is_overdue?(%Task{status: :cancelled}), do: false

  defp is_overdue?(%Task{due_date: due_date}) do
    Date.compare(due_date, Date.utc_today()) == :lt
  end
end
