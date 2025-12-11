import { useState, useEffect, useCallback } from 'react';
import { useAuth } from '../contexts/AuthContext';
import apiClient from '../api';
import { connectSocket } from '../socket';
import { format, parseISO } from 'date-fns';
import TaskForm from './TaskForm';
import TaskItem from './TaskItem';
import Statistics from './Statistics';
import './TaskList.css';

function TaskList() {
  const { user, token, logout } = useAuth();
  const [tasks, setTasks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [editingTask, setEditingTask] = useState(null);
  const [statistics, setStatistics] = useState(null);
  
  // Filters
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [priorityFilter, setPriorityFilter] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('');
  const [includeArchived, setIncludeArchived] = useState(false);
  
  // Pagination
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);

  const fetchTasks = useCallback(async () => {
    try {
      const params = {
        page,
        page_size: 20,
        ...(search && { search }),
        ...(statusFilter && { status: statusFilter }),
        ...(priorityFilter && { priority: priorityFilter }),
        ...(categoryFilter && { category: categoryFilter }),
        include_archived: includeArchived,
      };

      const response = await apiClient.get('/tasks', { params });
      setTasks(response.data.data);
      setTotalPages(response.data.meta.total_pages);
    } catch (error) {
      console.error('Failed to fetch tasks:', error);
    } finally {
      setLoading(false);
    }
  }, [page, search, statusFilter, priorityFilter, categoryFilter, includeArchived]);

  const fetchStatistics = async () => {
    try {
      const response = await apiClient.get('/tasks/statistics');
      setStatistics(response.data.data);
    } catch (error) {
      console.error('Failed to fetch statistics:', error);
    }
  };

  useEffect(() => {
    fetchTasks();
    fetchStatistics();
  }, [fetchTasks]);

  useEffect(() => {
    // Connect to WebSocket
    const handlers = {
      onTaskCreated: (payload) => {
        setTasks((prev) => [payload.task, ...prev]);
        fetchStatistics();
      },
      onTaskUpdated: (payload) => {
        setTasks((prev) =>
          prev.map((task) => (task.id === payload.task.id ? payload.task : task))
        );
        fetchStatistics();
      },
      onTaskCompleted: (payload) => {
        setTasks((prev) =>
          prev.map((task) => (task.id === payload.task.id ? payload.task : task))
        );
        fetchStatistics();
      },
      onTaskArchived: (payload) => {
        if (!includeArchived) {
          setTasks((prev) => prev.filter((task) => task.id !== payload.task.id));
        } else {
          setTasks((prev) =>
            prev.map((task) => (task.id === payload.task.id ? payload.task : task))
          );
        }
        fetchStatistics();
      },
      onTaskDeleted: (payload) => {
        setTasks((prev) => prev.filter((task) => task.id !== payload.task_id));
        fetchStatistics();
      },
    };

    connectSocket(token, user.id, handlers);
  }, [token, user.id, includeArchived]);

  const handleCreateTask = async (taskData) => {
    try {
      await apiClient.post('/tasks', { task: taskData });
      setShowForm(false);
      // Task will be added via WebSocket
    } catch (error) {
      console.error('Failed to create task:', error);
      alert('Failed to create task');
    }
  };

  const handleUpdateTask = async (id, taskData) => {
    try {
      await apiClient.put(`/tasks/${id}`, { task: taskData });
      setEditingTask(null);
      // Task will be updated via WebSocket
    } catch (error) {
      console.error('Failed to update task:', error);
      alert('Failed to update task');
    }
  };

  const handleDeleteTask = async (id) => {
    if (!confirm('Are you sure you want to delete this task?')) return;

    try {
      await apiClient.delete(`/tasks/${id}`);
      // Task will be removed via WebSocket
    } catch (error) {
      console.error('Failed to delete task:', error);
      alert('Failed to delete task');
    }
  };

  const handleMarkDone = async (id) => {
    try {
      await apiClient.patch(`/tasks/${id}/mark_done`);
      // Task will be updated via WebSocket
    } catch (error) {
      console.error('Failed to mark task as done:', error);
    }
  };

  const handleMarkInProgress = async (id) => {
    try {
      await apiClient.patch(`/tasks/${id}/mark_in_progress`);
      // Task will be updated via WebSocket
    } catch (error) {
      console.error('Failed to mark task as in progress:', error);
    }
  };

  const handleArchive = async (id) => {
    try {
      await apiClient.patch(`/tasks/${id}/archive`);
      // Task will be updated via WebSocket
    } catch (error) {
      console.error('Failed to archive task:', error);
    }
  };

  const handleResetFilters = () => {
    setSearch('');
    setStatusFilter('');
    setPriorityFilter('');
    setCategoryFilter('');
    setIncludeArchived(false);
    setPage(1);
  };

  if (loading) {
    return <div className="loading">Loading tasks...</div>;
  }

  return (
    <div className="task-list-container">
      <header className="app-header">
        <h1>📝 Todo App</h1>
        <div className="header-actions">
          <span className="user-email">{user.email}</span>
          <button onClick={logout} className="btn-secondary">
            Logout
          </button>
        </div>
      </header>

      {statistics && <Statistics stats={statistics} />}

      <div className="controls">
        <div className="search-bar">
          <input
            type="text"
            placeholder="Search tasks..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>

        <div className="filters">
          <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)}>
            <option value="">All Status</option>
            <option value="pending">Pending</option>
            <option value="in_progress">In Progress</option>
            <option value="completed">Completed</option>
            <option value="cancelled">Cancelled</option>
          </select>

          <select value={priorityFilter} onChange={(e) => setPriorityFilter(e.target.value)}>
            <option value="">All Priority</option>
            <option value="low">Low</option>
            <option value="medium">Medium</option>
            <option value="high">High</option>
          </select>

          <select value={categoryFilter} onChange={(e) => setCategoryFilter(e.target.value)}>
            <option value="">All Categories</option>
            <option value="work">Work</option>
            <option value="personal">Personal</option>
            <option value="shopping">Shopping</option>
            <option value="health">Health</option>
            <option value="other">Other</option>
          </select>

          <label className="checkbox-label">
            <input
              type="checkbox"
              checked={includeArchived}
              onChange={(e) => setIncludeArchived(e.target.checked)}
            />
            Include Archived
          </label>

          <button onClick={handleResetFilters} className="btn-secondary">
            Reset Filters
          </button>
        </div>

        <button onClick={() => setShowForm(true)} className="btn-primary">
          + New Task
        </button>
      </div>

      {showForm && (
        <TaskForm
          onSubmit={handleCreateTask}
          onCancel={() => setShowForm(false)}
        />
      )}

      {editingTask && (
        <TaskForm
          task={editingTask}
          onSubmit={(data) => handleUpdateTask(editingTask.id, data)}
          onCancel={() => setEditingTask(null)}
        />
      )}

      <div className="tasks">
        {tasks.length === 0 ? (
          <div className="empty-state">
            <p>No tasks found. Create your first task!</p>
          </div>
        ) : (
          tasks.map((task) => (
            <TaskItem
              key={task.id}
              task={task}
              onEdit={() => setEditingTask(task)}
              onDelete={() => handleDeleteTask(task.id)}
              onMarkDone={() => handleMarkDone(task.id)}
              onMarkInProgress={() => handleMarkInProgress(task.id)}
              onArchive={() => handleArchive(task.id)}
            />
          ))
        )}
      </div>

      {totalPages > 1 && (
        <div className="pagination">
          <button
            onClick={() => setPage((p) => Math.max(1, p - 1))}
            disabled={page === 1}
            className="btn-secondary"
          >
            Previous
          </button>
          <span>
            Page {page} of {totalPages}
          </span>
          <button
            onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
            disabled={page === totalPages}
            className="btn-secondary"
          >
            Next
          </button>
        </div>
      )}
    </div>
  );
}

export default TaskList;
