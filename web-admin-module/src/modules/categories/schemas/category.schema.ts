import { z } from "zod";
import { CATEGORY_TYPES } from "../constants";

/** Một schema cho cả tạo và sửa. Loại và nhóm không đổi được sau khi tạo, API cũng không nhận. */
export const categorySchema = z.object({
  name: z.string().min(1, "Chưa nhập tên"),
  icon: z.string(),
  transactionType: z.number().refine((type) => type in CATEGORY_TYPES, "Chưa chọn loại"),
  categoryGroupId: z.string().min(1, "Chưa chọn nhóm"),
  parentCategoryId: z.string(),
  isActive: z.boolean(),
});

export type CategoryFormData = z.infer<typeof categorySchema>;
