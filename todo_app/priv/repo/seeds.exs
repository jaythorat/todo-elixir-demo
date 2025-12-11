# Script for populating the database with sample data.
# Run: mix run priv/repo/seeds.exs

alias TodoApp.Repo
alias TodoApp.Accounts
alias TodoApp.Tasks

# Clear existing data
IO.puts("Clearing existing data...")
Repo.delete_all(TodoApp.Tasks.Task)
Repo.delete_all(TodoApp.Accounts.UserToken)
Repo.delete_all(TodoApp.Accounts.User)

# Create demo users
IO.puts("Creating demo users...")

{:ok, user1} =
  Accounts.register_user(%{
    email: "demo@example.com",
    password: "password123"
  })

{:ok, user2} =
  Accounts.register_user(%{
    email: "john@example.com",
    password: "password123"
  })

IO.puts("Created users: #{user1.email}, #{user2.email}")

# Create sample tasks for demo user
IO.puts("Creating sample tasks...")

# Work tasks
{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Complete project proposal",
    "description" => "Write and submit the Q4 project proposal to management",
    "status" => "in_progress",
    "priority" => "high",
    "category" => "work",
    "due_date" => Date.add(Date.utc_today(), 3)
  })

{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Review pull requests",
    "description" => "Review and merge pending PRs from the team",
    "status" => "pending",
    "priority" => "medium",
    "category" => "work",
    "due_date" => Date.add(Date.utc_today(), 1)
  })

{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Update documentation",
    "description" => "Update API documentation with new endpoints",
    "status" => "completed",
    "priority" => "low",
    "category" => "work"
  })

# Personal tasks
{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Book dentist appointment",
    "description" => "Schedule annual checkup",
    "status" => "pending",
    "priority" => "medium",
    "category" => "health",
    "due_date" => Date.add(Date.utc_today(), 7)
  })

{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Learn Elixir patterns",
    "description" => "Study functional programming patterns in Elixir",
    "status" => "in_progress",
    "priority" => "high",
    "category" => "personal"
  })

# Shopping tasks
{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Buy groceries",
    "description" => "Milk, eggs, bread, vegetables",
    "status" => "pending",
    "priority" => "medium",
    "category" => "shopping",
    "due_date" => Date.utc_today()
  })

{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Order new laptop charger",
    "description" => "Current charger is fraying",
    "status" => "pending",
    "priority" => "high",
    "category" => "shopping"
  })

# Overdue task
{:ok, _} =
  Tasks.create_task(user1.id, %{
    "title" => "Submit expense report",
    "description" => "November expenses",
    "status" => "pending",
    "priority" => "high",
    "category" => "work",
    "due_date" => Date.add(Date.utc_today(), -2)
  })

# Archived task
{:ok, archived_task} =
  Tasks.create_task(user1.id, %{
    "title" => "Old completed task",
    "description" => "This was completed and archived",
    "status" => "completed",
    "priority" => "low",
    "category" => "other"
  })

Tasks.archive_task(user1.id, archived_task)

# Create some tasks for user2
{:ok, _} =
  Tasks.create_task(user2.id, %{
    "title" => "Prepare presentation",
    "description" => "Create slides for Monday meeting",
    "status" => "in_progress",
    "priority" => "high",
    "category" => "work",
    "due_date" => Date.add(Date.utc_today(), 2)
  })

IO.puts("✓ Created sample tasks successfully!")
IO.puts("")
IO.puts("Demo accounts:")
IO.puts("  Email: demo@example.com")
IO.puts("  Password: password123")
IO.puts("")
IO.puts("  Email: john@example.com")
IO.puts("  Password: password123")
# and so on) as they will fail if something goes wrong.
