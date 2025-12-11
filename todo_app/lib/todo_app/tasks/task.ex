defmodule TodoApp.Tasks.Task do
  use Ecto.Schema
  import Ecto.Changeset

  @moduledoc """
  Task schema representing a todo item.

  Demonstrates Elixir's type system with enums for status, priority, and category.
  Uses binary_id (UUID) for security and belongs_to for user relationship.
  """

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  # Enum definitions - showcasing Elixir atoms
  @status_values [:pending, :in_progress, :completed, :cancelled]
  @priority_values [:low, :medium, :high]
  @category_values [:work, :personal, :shopping, :health, :other]

  schema "tasks" do
    field :title, :string
    field :description, :string
    field :status, Ecto.Enum, values: @status_values, default: :pending
    field :priority, Ecto.Enum, values: @priority_values, default: :medium
    field :category, Ecto.Enum, values: @category_values, default: :other
    field :due_date, :date
    field :archived_at, :utc_datetime

    belongs_to :user, TodoApp.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc """
  Returns valid status values for the task.
  Useful for frontend dropdowns and validation.
  """
  def status_values, do: @status_values

  @doc """
  Returns valid priority values for the task.
  """
  def priority_values, do: @priority_values

  @doc """
  Returns valid category values for the task.
  """
  def category_values, do: @category_values

  @doc """
  Changeset for creating and updating tasks.

  Demonstrates Elixir's pipe operator and composable validations.
  Each validation function takes a changeset and returns a changeset,
  allowing clean functional composition.
  """
  def changeset(task, attrs) do
    task
    |> cast(attrs, [:title, :description, :status, :priority, :category, :due_date, :user_id])
    |> validate_required([:title, :user_id])
    |> validate_length(:title, min: 1, max: 255)
    |> validate_length(:description, max: 2000)
    |> validate_inclusion(:status, @status_values)
    |> validate_inclusion(:priority, @priority_values)
    |> validate_inclusion(:category, @category_values)
    |> validate_due_date()
    |> foreign_key_constraint(:user_id)
  end

  @doc """
  Changeset for marking a task as done.
  Only updates the status field.
  """
  def mark_done_changeset(task) do
    change(task, status: :completed)
  end

  @doc """
  Changeset for marking a task as in progress.
  """
  def mark_in_progress_changeset(task) do
    change(task, status: :in_progress)
  end

  @doc """
  Changeset for archiving a task.
  Sets archived_at to current UTC time.
  """
  def archive_changeset(task) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    change(task, archived_at: now)
  end

  # Private validation functions

  defp validate_due_date(changeset) do
    # Allow past due dates - users might need to record tasks that are already overdue
    changeset
  end
end
