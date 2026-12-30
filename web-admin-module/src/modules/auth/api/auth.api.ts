import { http } from "@/shared/lib";
import type { LoginPayload, LoginResponse } from "../types/auth.types";

export interface RegisterPayload {
  email: string;
  password: string;
  fullName: string;
  phoneNumber?: string;
}

export interface ForgotPasswordPayload {
  email: string;
}

export interface ResetPasswordPayload {
  token: string;
  newPassword: string;
}

export const authApi = {
  login: (data: LoginPayload) =>
    http.post<LoginResponse>("/api/auth/login", data),
  register: (data: RegisterPayload) =>
    http.post<LoginResponse>("/api/auth/register", data),
  forgotPassword: (data: ForgotPasswordPayload) =>
    http.post("/api/auth/forgot-password", data),
  resetPassword: (data: ResetPasswordPayload) =>
    http.post<{ message: string }>("/api/auth/reset-password", data),
};
