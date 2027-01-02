import { http } from "@/shared/lib";
import type { AdminDto, LoginPayload, LoginResponse } from "../types/auth.types";

export interface ProfilePayload {
  fullName: string;
  phoneNumber: string;
}

export interface ChangePasswordPayload {
  currentPassword: string;
  newPassword: string;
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
  updateProfile: (data: ProfilePayload) => http.put<{ admin: AdminDto }>("/api/auth/profile", data),
  changePassword: (data: ChangePasswordPayload) => http.post("/api/auth/change-password", data),
  forgotPassword: (data: ForgotPasswordPayload) =>
    http.post("/api/auth/forgot-password", data),
  resetPassword: (data: ResetPasswordPayload) =>
    http.post<{ message: string }>("/api/auth/reset-password", data),
};
