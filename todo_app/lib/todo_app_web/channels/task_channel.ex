defmodule TodoAppWeb.TaskChannel do
  use TodoAppWeb, :channel

  @moduledoc """
  TaskChannel for real-time task updates.

  Demonstrates Phoenix Channels for WebSocket communication and
  Elixir's OTP concurrency model. Each connected client gets its own
  process, showcasing lightweight concurrency.

  Clients subscribe to their user-specific topic: "tasks:USER_ID"
  and receive real-time broadcasts when tasks are created, updated, or deleted.
  """

  @doc """
  Join the task channel.

  Pattern matches on the topic to extract user_id and verify
  the authenticated user owns this channel. This showcases
  authorization at the channel level.

  Returns {:ok, socket} if authorized, {:error, reason} otherwise.
  """
  def join("tasks:" <> user_id, _payload, socket) do
    # Verify the socket's user matches the requested channel
    if socket.assigns.current_user.id == user_id do
      {:ok, socket}
    else
      {:error, %{reason: "unauthorized"}}
    end
  end

  @doc """
  Handle incoming "ping" message from client.

  Demonstrates bidirectional communication. Client can send
  "ping" and server responds with "pong".
  """
  def handle_in("ping", _payload, socket) do
    {:reply, {:ok, %{message: "pong"}}, socket}
  end

  @doc """
  Handle client requesting task sync.

  This could be called when client reconnects and wants
  to sync their task list. For now, just acknowledge.
  """
  def handle_in("sync_tasks", _payload, socket) do
    {:reply, {:ok, %{message: "sync acknowledged"}}, socket}
  end

  @doc """
  Handle PubSub broadcasts for task events.

  These are sent from the Tasks context when tasks are modified.
  Demonstrates the Observer pattern in Elixir with PubSub.

  Pattern matching on different event types allows clean handling
  of various task lifecycle events.
  """
  def handle_info({:task_created, task}, socket) do
    push(socket, "task:created", %{task: serialize_task(task)})
    {:noreply, socket}
  end

  def handle_info({:task_updated, task}, socket) do
    push(socket, "task:updated", %{task: serialize_task(task)})
    {:noreply, socket}
  end

  def handle_info({:task_completed, task}, socket) do
    push(socket, "task:completed", %{task: serialize_task(task)})
    {:noreply, socket}
  end

  def handle_info({:task_archived, task}, socket) do
    push(socket, "task:archived", %{task: serialize_task(task)})
    {:noreply, socket}
  end

  def handle_info({:task_deleted, task}, socket) do
    push(socket, "task:deleted", %{task_id: task.id})
    {:noreply, socket}
  end

  # Private helper to serialize task for WebSocket transmission
  defp serialize_task(task) do
    TodoAppWeb.TaskJSON.data(task)
  end
end
