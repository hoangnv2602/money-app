import { http } from "@/shared/lib";

export interface ResetPasswordPayload {
  token: string;
  newPassword: string;
}

export const resetPasswordApi = (data: ResetPasswordPayload) =>
  http.post<{ message: string }>("/api/auth/reset-password", data);
