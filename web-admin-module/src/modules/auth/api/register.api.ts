import { http } from "@/shared/lib";
import type { LoginResponse } from "../types/auth.types";

export interface RegisterPayload {
  email: string;
  password: string;
  fullName: string;
  phoneNumber?: string;
}

export const registerApi = (data: RegisterPayload) =>
  http.post<LoginResponse>("/api/auth/register", data);
