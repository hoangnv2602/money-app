import { http } from "@/shared/lib";
import type { LoginPayload, LoginResponse } from "../types/auth.types";

export const loginApi = (data: LoginPayload) =>
  http.post<LoginResponse>("/api/auth/login", data);
