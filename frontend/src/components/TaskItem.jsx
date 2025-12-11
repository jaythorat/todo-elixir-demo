import { format, parseISO, isPast } from 'date-fns';

function TaskItem({ task, onEdit, onDelete, onMarkDone, onMarkInProgress, onArchive }) {
  const isOverdue = task.due_date && isPast(parseISO(task.due_date)) && task.status !== 'completed';

  const getPriorityClass = (priority) => {
    return `priority priority-${priority}`;
  };

  const getStatusClass = (status) => {
    return `status status-${status}`;
  };

  const getCategoryEmoji = (category) => {
    const emojis = {
      work: '💼',
      personal: '👤',
      shopping: '🛒',
      health: '🏥',
      other: '📌',
    };
    return emojis[category] || '📌';
  };

  return (
    <div className={`task-item ${task.archived ? 'archived' : ''} ${isOverdue ? 'overdue' : ''}`}>
      <div className="task-header">
        <div className="task-title-row">
          <h3>{task.title}</h3>
          <div className="task-badges">
            <span className={getPriorityClass(task.priority)}>
              {task.priority}
            </span>
            <span className={getStatusClass(task.status)}>
              {task.status.replace('_', ' ')}
            </span>
            {task.archived && <span className="archived-badge">Archived</span>}
          </div>
        </div>
        
        <div className="task-meta">
          <span className="category">
            {getCategoryEmoji(task.category)} {task.category}
          </span>
          {task.due_date && (
            <span className={`due-date ${isOverdue ? 'overdue-text' : ''}`}>
              📅 Due: {format(parseISO(task.due_date), 'MMM dd, yyyy')}
              {isOverdue && ' (Overdue)'}
            </span>
          )}
        </div>
      </div>

      {task.description && (
        <p className="task-description">{task.description}</p>
      )}

      <div className="task-footer">
        <div className="task-timestamps">
          <small>Created: {format(parseISO(task.inserted_at), 'MMM dd, yyyy HH:mm')}</small>
          {task.completed_at && (
            <small>Completed: {format(parseISO(task.completed_at), 'MMM dd, yyyy HH:mm')}</small>
          )}
        </div>

        <div className="task-actions">
          {task.status !== 'completed' && !task.archived && (
            <button onClick={onMarkDone} className="btn-action btn-complete" title="Mark as Done">
              ✓
            </button>
          )}
          
          {task.status === 'completed' && !task.archived && (
            <button onClick={onMarkInProgress} className="btn-action btn-progress" title="Mark as In Progress">
              ↻
            </button>
          )}

          {!task.archived && (
            <>
              <button onClick={onEdit} className="btn-action btn-edit" title="Edit">
                ✎
              </button>
              <button onClick={onArchive} className="btn-action btn-archive" title="Archive">
                📦
              </button>
            </>
          )}

          <button onClick={onDelete} className="btn-action btn-delete" title="Delete">
            🗑
          </button>
        </div>
      </div>
    </div>
  );
}

export default TaskItem;
