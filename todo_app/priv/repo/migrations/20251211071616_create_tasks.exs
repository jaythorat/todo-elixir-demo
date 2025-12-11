defmodule TodoApp.Repo.Migrations.CreateTasks do
  use Ecto.Migration

  def change do
    create table(:tasks, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :title, :string, null: false
      add :description, :text
      add :status, :string, null: false, default: "pending"
      add :priority, :string, null: false, default: "medium"
      add :category, :string, null: false, default: "other"
      add :due_date, :date
      add :archived_at, :utc_datetime
      add :user_id, references(:users, on_delete: :delete_all, type: :binary_id), null: false

      timestamps(type: :utc_datetime)
    end

    # Indexes for performance
    create index(:tasks, [:user_id])
    create index(:tasks, [:user_id, :status])
    create index(:tasks, [:user_id, :archived_at])
    create index(:tasks, [:due_date])
    create index(:tasks, [:category])
    create index(:tasks, [:priority])

    # Check constraints to ensure valid enum values
    create constraint(:tasks, :valid_status,
             check: "status IN ('pending', 'in_progress', 'completed', 'cancelled')"
           )

    create constraint(:tasks, :valid_priority,
             check: "priority IN ('low', 'medium', 'high')"
           )

    create constraint(:tasks, :valid_category,
             check: "category IN ('work', 'personal', 'shopping', 'health', 'other')"
           )
  end
end
