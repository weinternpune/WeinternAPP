import { AuditLog } from "../models";
export const audit = (actor: string, action: string, target: string, detail?: object) =>
  AuditLog.create({ actor, action, target, detail });
