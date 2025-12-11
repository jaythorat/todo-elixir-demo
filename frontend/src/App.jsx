import { useAuth } from './contexts/AuthContext';
import Login from './components/Login';
import Register from './components/Register';
import TaskList from './components/TaskList';
import './App.css';

function App() {
  const { user, loading, showRegister, setShowRegister } = useAuth();

  if (loading) {
    return (
      <div className="loading-screen">
        <div className="spinner"></div>
        <p>Loading...</p>
      </div>
    );
  }

  if (!user) {
    return showRegister ? <Register /> : <Login />;
  }

  return <TaskList />;
}

export default App;
