import { http } from "@/shared/lib";

export interface ForgotPasswordPayload {
  email: string;
}

export const forgotPasswordApi = (data: ForgotPasswordPayload) =>
  http.post("/api/auth/forgot-password", data);
