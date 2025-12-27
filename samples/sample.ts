// TypeScript Sample
interface User {
  id: number;
  name: string;
  email: string;
  role: 'admin' | 'user' | 'guest';
  createdAt: Date;
}

interface ApiResponse<T> {
  data: T;
  status: number;
  message: string;
}

type UserCreateDto = Omit<User, 'id' | 'createdAt'>;

class UserRepository {
  private users: Map<number, User> = new Map();
  private nextId = 1;

  async findById(id: number): Promise<User | undefined> {
    return this.users.get(id);
  }

  async findAll(): Promise<User[]> {
    return Array.from(this.users.values());
  }

  async create(dto: UserCreateDto): Promise<User> {
    const user: User = {
      ...dto,
      id: this.nextId++,
      createdAt: new Date(),
    };
    this.users.set(user.id, user);
    return user;
  }

  async update(id: number, updates: Partial<UserCreateDto>): Promise<User | null> {
    const user = this.users.get(id);
    if (!user) return null;

    const updated = { ...user, ...updates };
    this.users.set(id, updated);
    return updated;
  }

  async delete(id: number): Promise<boolean> {
    return this.users.delete(id);
  }
}

// Generic function
function wrapResponse<T>(data: T, status = 200): ApiResponse<T> {
  return {
    data,
    status,
    message: status === 200 ? 'Success' : 'Error',
  };
}

// Type guards
function isAdmin(user: User): user is User & { role: 'admin' } {
  return user.role === 'admin';
}

// Async/await with error handling
async function main(): Promise<void> {
  const repo = new UserRepository();

  const user = await repo.create({
    name: 'John Doe',
    email: 'john@example.com',
    role: 'admin',
  });

  console.log('Created user:', user);

  if (isAdmin(user)) {
    console.log('User is an admin');
  }
}

export { User, UserRepository, wrapResponse };
