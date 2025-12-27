// JavaScript Sample
const API_URL = 'https://api.example.com';

async function fetchUsers() {
  try {
    const response = await fetch(`${API_URL}/users`);
    const data = await response.json();
    return data.map(user => ({
      id: user.id,
      name: user.name,
      email: user.email,
    }));
  } catch (error) {
    console.error('Failed to fetch users:', error);
    throw error;
  }
}

class UserService {
  constructor(baseUrl) {
    this.baseUrl = baseUrl;
  }

  async getUser(id) {
    const response = await fetch(`${this.baseUrl}/users/${id}`);
    return response.json();
  }

  async createUser(userData) {
    const response = await fetch(`${this.baseUrl}/users`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(userData),
    });
    return response.json();
  }
}

// Arrow function with destructuring
const formatUser = ({ name, email, role = 'user' }) => {
  return `${name} <${email}> [${role}]`;
};

// Array methods
const numbers = [1, 2, 3, 4, 5];
const doubled = numbers.map(n => n * 2);
const evens = numbers.filter(n => n % 2 === 0);
const sum = numbers.reduce((acc, n) => acc + n, 0);

export { fetchUsers, UserService, formatUser };
