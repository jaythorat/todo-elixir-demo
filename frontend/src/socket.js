import { Socket } from 'phoenix';
import { WS_BASE_URL } from './config';

let socket = null;
let channel = null;

export const connectSocket = (token, userId, handlers = {}) => {
  if (socket) {
    socket.disconnect();
  }

  socket = new Socket(WS_BASE_URL, {
    params: { token },
  });

  socket.connect();

  channel = socket.channel(`tasks:${userId}`, {});

  // Handle task events
  channel.on('task:created', handlers.onTaskCreated || (() => {}));
  channel.on('task:updated', handlers.onTaskUpdated || (() => {}));
  channel.on('task:completed', handlers.onTaskCompleted || (() => {}));
  channel.on('task:archived', handlers.onTaskArchived || (() => {}));
  channel.on('task:deleted', handlers.onTaskDeleted || (() => {}));

  channel
    .join()
    .receive('ok', () => console.log('Connected to tasks channel'))
    .receive('error', (resp) => console.error('Failed to join channel:', resp));

  return { socket, channel };
};

export const disconnectSocket = () => {
  if (channel) {
    channel.leave();
    channel = null;
  }
  if (socket) {
    socket.disconnect();
    socket = null;
  }
};

export const syncTasks = () => {
  if (channel) {
    channel.push('sync_tasks', {});
  }
};
