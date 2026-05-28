import { apiClient } from '@/lib/apiClient';
import type { LoginRequest, LoginResponse } from '@/types';

export const authApi = {
  login: (data: LoginRequest) =>
    apiClient.post<LoginResponse>('/api/v1/auth/login', data),

  logout: () =>
    apiClient.post('/api/v1/auth/logout'),

  refresh: (refreshToken: string) =>
    apiClient.post('/api/v1/auth/refresh', { refreshToken }),

  me: () =>
    apiClient.get<LoginResponse['user']>('/api/v1/auth/me'),
};