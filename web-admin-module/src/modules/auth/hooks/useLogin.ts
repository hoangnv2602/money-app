"use client";

import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { loginApi } from "@/modules/auth/api";
import { authStore } from "@/modules/auth/store";
import { authService } from "@/modules/auth/services";
import type { LoginPayload, LoginResponse } from "@/modules/auth/types";

interface UseLoginOptions {
  onSuccess?: (data: LoginResponse) => void;
  onError?: (error: Error) => void;
}

export function useLogin(options?: UseLoginOptions) {
  const router = useRouter();

  return useMutation<LoginResponse, Error, LoginPayload>({
    mutationFn: loginApi,

    onSuccess: (data) => {
      // Get user and token from response using service
      const user = authService.getUser(data);
      const token = authService.getToken(data);

      // Store auth data in authStore (handles localStorage + cookie internally)
      if (user && token) {
        authStore.login(user, token, data.expiresAt);
        toast.success("Login successful!");
        router.push("/dashboard");
      } else {
        toast.error("Invalid login response");
      }

      options?.onSuccess?.(data);
    },

    onError: (error) => {
      toast.error(error.message || "Login failed. Please check your credentials.");
      options?.onError?.(error);
    },
  });
}
