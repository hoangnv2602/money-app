import { z } from "zod";

export const createPermissionSchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  module: z.string().min(1, "Module is required"),
  canView: z.boolean().optional().default(true),
  canCreate: z.boolean().optional().default(true),
  canUpdate: z.boolean().optional().default(true),
  canDelete: z.boolean().optional().default(true),
});

export const updatePermissionSchema = z.object({
  name: z.string().min(1, "Name is required").optional(),
  description: z.string().optional(),
  module: z.string().min(1, "Module is required").optional(),
  canView: z.boolean().optional(),
  canCreate: z.boolean().optional(),
  canUpdate: z.boolean().optional(),
  canDelete: z.boolean().optional(),
});

export type CreatePermissionFormData = z.infer<typeof createPermissionSchema>;
export type UpdatePermissionFormData = z.infer<typeof updatePermissionSchema>;
