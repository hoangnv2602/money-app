"use client";

import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { authApi } from "@/modules/auth/api";
import { authStore } from "@/modules/auth/store";
import { userFromLoginResponse } from "@/modules/auth/utils";
import { homeOf } from "@/core/navigation";
import type { LoginPayload, LoginResponse } from "@/modules/auth/types";

interface UseLoginOptions {
  onSuccess?: (data: LoginResponse) => void;
  onError?: (error: Error) => void;
}

export function useLogin(options?: UseLoginOptions) {
  const router = useRouter();

  return useMutation<LoginResponse, Error, LoginPayload>({
    mutationFn: authApi.login,

    onSuccess: (data) => {
      // Người đăng nhập có thể là admin hoặc customer; utils đưa về một kiểu User.
      const user = userFromLoginResponse(data);
      const token = data.accessToken;

      // Store auth data in authStore (handles localStorage + cookie internally)
      if (user && token) {
        authStore.login(user, token, data.expiresAt);
        toast.success("Đăng nhập thành công");
        router.push(homeOf(user));
      } else {
        toast.error("Máy chủ trả về dữ liệu không hợp lệ");
      }

      options?.onSuccess?.(data);
    },

    onError: (error) => {
      toast.error(error.message || "Không đăng nhập được, hãy kiểm tra email và mật khẩu.");
      options?.onError?.(error);
    },
  });
}
