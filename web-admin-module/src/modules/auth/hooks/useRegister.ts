"use client";

import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { authStore } from "@/modules/auth/store";
import { userFromLoginResponse } from "@/modules/auth/utils";
import type { LoginResponse } from "@/modules/auth/types";
import type { RegisterFormData } from "@/modules/auth/schemas";
import { authApi } from "@/modules/auth/api";

interface UseRegisterOptions {
  onSuccess?: (data: LoginResponse) => void;
  onError?: (error: Error) => void;
}

export function useRegister(options?: UseRegisterOptions) {
  const router = useRouter();

  return useMutation<LoginResponse, Error, RegisterFormData>({
    mutationFn: (data) =>
      authApi.register({
        email: data.email,
        password: data.password,
        fullName: data.fullName,
        phoneNumber: data.phoneNumber,
      }),

    onSuccess: (data) => {
      // Get user and token from response using service
      const user = userFromLoginResponse(data);
      const token = data.accessToken;

      // Store auth data in authStore (handles localStorage + cookie internally)
      if (user && token) {
        authStore.login(user, token, data.expiresAt);
        toast.success("Registration successful!");
        router.push("/dashboard");
      } else {
        // If no user returned, registration succeeded but need to login
        toast.success("Registration successful! Please login.");
        router.push("/login");
      }

      options?.onSuccess?.(data);
    },

    onError: (error) => {
      toast.error(error.message || "Registration failed. Please try again.");
      options?.onError?.(error);
    },
  });
}
