const API_BASE = '/api/v1';

function getToken() {
  return localStorage.getItem('access_token');
}

function setTokens(access, refresh, user) {
  localStorage.setItem('access_token', access);
  if (refresh) localStorage.setItem('refresh_token', refresh);
  if (user) localStorage.setItem('user', JSON.stringify(user));
}

function clearAuth() {
  localStorage.removeItem('access_token');
  localStorage.removeItem('refresh_token');
  localStorage.removeItem('user');
}

function getUser() {
  const u = localStorage.getItem('user');
  return u ? JSON.parse(u) : null;
}

function isLoggedIn() {
  return !!getToken();
}

async function api(path, options = {}) {
  const headers = {
    'Content-Type': 'application/json',
    ...(options.headers || {}),
  };

  const token = getToken();
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  const res = await fetch(API_BASE + path, {
    ...options,
    headers,
  });

  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    throw new Error(data.error || `HTTP ${res.status}`);
  }
  return data;
}

// Auth
async function register(email, password, name) {
  const data = await api('/auth/register', {
    method: 'POST',
    body: JSON.stringify({ email, password, name }),
  });
  setTokens(data.access_token, data.refresh_token, data.user);
  return data;
}

async function login(email, password) {
  const data = await api('/auth/login', {
    method: 'POST',
    body: JSON.stringify({ email, password }),
  });
  setTokens(data.access_token, data.refresh_token, data.user);
  return data;
}

// Roadmap
async function getRoadmap() {
  return api('/roadmap');
}

async function getTopic(id) {
  return api(`/topics/${id}`);
}

// Progress
async function completeTopic(id) {
  return api(`/progress/topics/${id}/complete`, { method: 'POST' });
}

async function completeTask(id, code) {
  return api(`/progress/tasks/${id}/complete`, {
    method: 'POST',
    body: JSON.stringify({ code }),
  });
}

async function getProgressSummary() {
  return api('/progress/summary');
}

// Code
async function runCode(code) {
  return api('/code/run', {
    method: 'POST',
    body: JSON.stringify({ code }),
  });
}
