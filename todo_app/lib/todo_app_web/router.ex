defmodule TodoAppWeb.Router do
  use TodoAppWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authenticated do
    plug TodoAppWeb.Auth.Pipeline
  end

  # Public API routes (v1)
  scope "/api/v1", TodoAppWeb do
    pipe_through :api

    # Authentication endpoints
    post "/users/register", UserController, :register
    post "/users/login", UserController, :login
  end

  # Protected API routes (v1)
  scope "/api/v1", TodoAppWeb do
    pipe_through [:api, :authenticated]

    # Task endpoints
    get "/tasks", TaskController, :index
    post "/tasks", TaskController, :create
    get "/tasks/statistics", TaskController, :statistics
    get "/tasks/:id", TaskController, :show
    put "/tasks/:id", TaskController, :update
    patch "/tasks/:id", TaskController, :update
    delete "/tasks/:id", TaskController, :delete
    patch "/tasks/:id/mark_done", TaskController, :mark_done
    patch "/tasks/:id/mark_in_progress", TaskController, :mark_in_progress
    patch "/tasks/:id/archive", TaskController, :archive
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:todo_app, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: TodoAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
