import { EditRolePage } from "@/modules/roles";

export default function EditRoleRoute({ params }: { params: Promise<{ id: string }> }) {
  return <EditRolePage params={params} />;
}
