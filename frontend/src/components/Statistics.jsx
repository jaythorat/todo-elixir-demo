function Statistics({ stats }) {
  return (
    <div className="statistics">
      <div className="stat-card">
        <div className="stat-value">{stats.total_tasks}</div>
        <div className="stat-label">Total Tasks</div>
      </div>

      <div className="stat-card">
        <div className="stat-value">{stats.pending_tasks}</div>
        <div className="stat-label">Pending</div>
      </div>

      <div className="stat-card">
        <div className="stat-value">{stats.in_progress_tasks}</div>
        <div className="stat-label">In Progress</div>
      </div>

      <div className="stat-card stat-success">
        <div className="stat-value">{stats.completed_tasks}</div>
        <div className="stat-label">Completed</div>
      </div>

      {stats.overdue_tasks > 0 && (
        <div className="stat-card stat-danger">
          <div className="stat-value">{stats.overdue_tasks}</div>
          <div className="stat-label">Overdue</div>
        </div>
      )}

      {stats.completion_rate !== null && (
        <div className="stat-card stat-info">
          <div className="stat-value">{stats.completion_rate}%</div>
          <div className="stat-label">Completion Rate</div>
        </div>
      )}
    </div>
  );
}

export default Statistics;
