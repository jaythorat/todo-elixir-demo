# Elixir Todo Application

A modern, full-stack todo application built with **Elixir/Phoenix** backend and **React** frontend. This project demonstrates functional programming paradigms in Elixir, real-time updates with Phoenix Channels, and a clean, production-ready architecture.

## 🎯 Features

### Core Functionality
- ✅ **User Authentication** - Register, login, token-based API authentication
- ✅ **CRUD Operations** - Create, read, update, and delete tasks
- ✅ **Task Management** - Title, description, status, priority, category, due dates
- ✅ **Status Tracking** - Pending, In Progress, Completed, Cancelled
- ✅ **Priority Levels** - Low, Medium, High
- ✅ **Categories** - Work, Personal, Shopping, Health, Other
- ✅ **Archive Functionality** - Archive completed tasks without deletion

### Advanced Features
- 🔍 **Search & Filtering** - Search by keywords, filter by status/priority/category
- 📊 **Pagination** - Efficient data loading with page-based navigation
- 📈 **Statistics Dashboard** - Track completion rates, overdue tasks, progress
- ⚡ **Real-time Updates** - WebSocket-based live updates across clients
- 🎨 **Modern UI** - Clean, responsive React interface with CSS animations
- 🏗️ **Modular Architecture** - Phoenix Contexts, composable query functions

## 🛠️ Tech Stack

### Backend
- **Elixir 1.19.4** on **Erlang/OTP 28**
- **Phoenix 1.8.3** - Web framework (API-only mode)
- **PostgreSQL 17.7** - Database with UUID primary keys
- **Ecto** - Database wrapper and query DSL
- **Phoenix PubSub** - Real-time message broadcasting
- **Phoenix Channels** - WebSocket communication
- **Bcrypt** - Password hashing

### Frontend
- **React 18** - UI library
- **Vite** - Build tool and dev server
- **Axios** - HTTP client
- **Phoenix JavaScript Client** - WebSocket client
- **date-fns** - Date formatting utilities

## 📦 Installation & Setup

### Prerequisites
- Elixir 1.19+ with Erlang/OTP 28+
- PostgreSQL 17+
- Node.js 18+ and npm
- Git

### Backend Setup

1. **Clone the repository and navigate to backend:**
   ```bash
   cd todo_app
   ```

2. **Install Elixir dependencies:**
   ```bash
   mix deps.get
   ```

3. **Configure database:**
   Edit `config/dev.exs` if needed (default: postgres/postgres on localhost:5432)

4. **Create and migrate database:**
   ```bash
   mix ecto.create
   mix ecto.migrate
   ```

5. **Load seed data (optional):**
   ```bash
   mix run priv/repo/seeds.exs
   ```

6. **Start Phoenix server:**
   ```bash
   mix phx.server
   ```

Backend will run on **http://localhost:4000**

### Frontend Setup

1. **Navigate to frontend directory:**
   ```bash
   cd ../frontend
   ```

2. **Install npm dependencies:**
   ```bash
   npm install
   ```

3. **Start development server:**
   ```bash
   npm run dev
   ```

Frontend will run on **http://localhost:5173**

### Demo Account

After running seeds, you can login with:
- **Email:** demo@example.com
- **Password:** password123

## 🏗️ Architecture & Code Structure

### Backend Architecture (Elixir Functional Programming Patterns)

#### 1. Phoenix Contexts - Business Logic Separation
```elixir
# lib/todo_app/accounts.ex - Authentication context
# lib/todo_app/tasks.ex - Task management context
```
Each context encapsulates related business logic, following domain-driven design principles.

#### 2. Composable Query Functions (Functional Paradigm)
```elixir
# lib/todo_app/tasks/query.ex
Task
|> Query.by_user(user_id)
|> Query.by_status("pending")
|> Query.by_priority("high")
|> Query.search("meeting")
|> Query.paginate(page: 1, page_size: 20)
|> Repo.all()
```

This demonstrates **function composition** - each query function:
- Takes a query as input
- Returns a modified query as output
- Can be chained with the pipe operator `|>`
- Is pure (no side effects)

#### 3. Pattern Matching for Flow Control
```elixir
# Instead of if/else, Elixir uses pattern matching:
with {:ok, user} <- Accounts.register_user(user_params),
     {:ok, token} <- Accounts.generate_user_api_token(user) do
  {:ok, %{user: user, token: token}}
else
  {:error, changeset} -> {:error, changeset}
end
```

#### 4. Immutability
All data structures are immutable. Ecto Changesets validate and transform data without mutating the original:
```elixir
changeset = task
  |> cast(attrs, [:title, :description, :status])
  |> validate_required([:title, :status])
  |> validate_inclusion(:status, ["pending", "in_progress", "completed"])
```

#### 5. Enums with Ecto
```elixir
field :status, Ecto.Enum, values: [:pending, :in_progress, :completed, :cancelled]
field :priority, Ecto.Enum, values: [:low, :medium, :high]
```

#### 6. Real-time Broadcasting with PubSub
```elixir
Phoenix.PubSub.broadcast(
  TodoApp.PubSub,
  "tasks:#{user_id}",
  {:task_created, %{task: task}}
)
```

### Directory Structure

```
todo_app/                          # Backend (Phoenix)
├── lib/
│   ├── todo_app/                  # Business logic
│   │   ├── accounts/              # Authentication domain
│   │   │   ├── user.ex           # User schema
│   │   │   └── user_token.ex     # Token schema
│   │   ├── accounts.ex           # Accounts context
│   │   ├── tasks/                 # Task domain
│   │   │   ├── task.ex           # Task schema with enums
│   │   │   └── query.ex          # Composable query functions
│   │   └── tasks.ex              # Tasks context
│   ├── todo_app_web/              # Web interface
│   │   ├── auth/
│   │   │   └── pipeline.ex       # Bearer token authentication
│   │   ├── channels/
│   │   │   ├── task_channel.ex   # WebSocket channel
│   │   │   └── user_socket.ex    # Socket authentication
│   │   ├── controllers/
│   │   │   ├── task_controller.ex
│   │   │   ├── user_controller.ex
│   │   │   ├── fallback_controller.ex
│   │   │   ├── task_json.ex      # JSON views
│   │   │   ├── user_json.ex
│   │   │   └── changeset_json.ex
│   │   └── router.ex             # API routes
│   └── priv/repo/
│       ├── migrations/            # Database migrations
│       └── seeds.exs             # Sample data
│
frontend/                          # Frontend (React)
├── src/
│   ├── api.js                    # Axios HTTP client
│   ├── socket.js                 # Phoenix Socket client
│   ├── config.js                 # API configuration
│   ├── contexts/
│   │   └── AuthContext.jsx       # Authentication state
│   ├── components/
│   │   ├── Login.jsx             # Login form
│   │   ├── Register.jsx          # Registration form
│   │   ├── TaskList.jsx          # Main task list with filters
│   │   ├── TaskItem.jsx          # Individual task card
│   │   ├── TaskForm.jsx          # Create/edit modal
│   │   ├── Statistics.jsx        # Stats dashboard
│   │   ├── Auth.css              # Auth styling
│   │   └── TaskList.css          # Task UI styling
│   ├── App.jsx                   # Root component
│   └── main.jsx                  # App entry point
└── package.json                  # Dependencies
```

## 🌐 API Endpoints

### Authentication
- `POST /api/v1/users/register` - Register new user
- `POST /api/v1/users/login` - Login and get token

### Tasks (requires Bearer token)
- `GET /api/v1/tasks` - List tasks with pagination and filters
  - Query params: `page`, `page_size`, `status`, `priority`, `category`, `search`, `include_archived`
- `POST /api/v1/tasks` - Create new task
- `GET /api/v1/tasks/:id` - Get single task
- `PUT /api/v1/tasks/:id` - Update task
- `DELETE /api/v1/tasks/:id` - Delete task
- `PATCH /api/v1/tasks/:id/mark_done` - Mark as completed
- `PATCH /api/v1/tasks/:id/mark_in_progress` - Mark as in progress
- `PATCH /api/v1/tasks/:id/archive` - Archive task
- `GET /api/v1/tasks/statistics` - Get user statistics

### WebSocket
- Connect to: `ws://localhost:4000/socket?token=YOUR_API_TOKEN`
- Subscribe to: `tasks:USER_ID`
- Events: `task_created`, `task_updated`, `task_completed`, `task_archived`, `task_deleted`

## 📚 Key Learning Points - Elixir Functional Programming

### 1. **Immutability**
Everything is immutable. When you "update" data, you create a new copy:
```elixir
# This doesn't mutate task, it returns a new changeset
changeset = Task.changeset(task, %{status: "completed"})
```

### 2. **Pattern Matching**
Elixir's most powerful feature for control flow:
```elixir
case Repo.insert(changeset) do
  {:ok, task} -> {:ok, task}
  {:error, changeset} -> {:error, changeset}
end
```

### 3. **Pipe Operator**
Transform data through a series of functions:
```elixir
"hello world"
|> String.upcase()
|> String.split()
|> Enum.join("-")
# Result: "HELLO-WORLD"
```

### 4. **Higher-Order Functions**
Functions that take or return functions:
```elixir
Enum.map([1, 2, 3], fn x -> x * 2 end)
Enum.filter(tasks, fn task -> task.status == "pending" end)
```

### 5. **No Side Effects (Pure Functions)**
Query module functions don't modify state, they transform queries:
```elixir
def by_status(query, status) do
  from t in query, where: t.status == ^status
end
```

### 6. **Ecto Changesets**
Declarative data validation and transformation:
```elixir
def changeset(task, attrs) do
  task
  |> cast(attrs, [:title, :description, :status])
  |> validate_required([:title])
  |> validate_length(:title, min: 1, max: 200)
end
```

### 7. **Processes and Concurrency**
Phoenix Channels run in separate processes, enabling concurrent real-time updates.

## 🧪 Testing (Coming Soon)

```bash
# Run all tests
mix test

# Run with coverage
mix test --cover

# Run specific test file
mix test test/todo_app/tasks_test.exs
```

## 🚀 Deployment Considerations

### Backend
- Set `SECRET_KEY_BASE` environment variable
- Configure production database in `config/prod.exs`
- Use `MIX_ENV=prod mix release` to create production build

### Frontend
- Run `npm run build` to create production bundle
- Serve static files from `dist/` directory
- Update `API_BASE_URL` in config.js to production API URL

## 📖 Additional Resources

- [Elixir Documentation](https://elixir-lang.org/docs.html)
- [Phoenix Framework](https://www.phoenixframework.org/)
- [Phoenix Channels Guide](https://hexdocs.pm/phoenix/channels.html)
- [Ecto Documentation](https://hexdocs.pm/ecto/Ecto.html)

## 🤝 Contributing

This is a learning project demonstrating Elixir's functional programming paradigm. Feel free to fork and experiment!

## 📝 License

MIT License - Feel free to use this project for learning purposes.

---

**Built with ❤️ to demonstrate Elixir's functional programming in action**
