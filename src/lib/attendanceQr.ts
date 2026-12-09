export const ATTENDANCE_QR_TYPE = "GYC_ATTENDANCE" as const;
export const ATTENDANCE_QR_VERSION = 1 as const;

export interface AttendanceQrPayload {
  type: typeof ATTENDANCE_QR_TYPE;
  rut: string;
  v: typeof ATTENDANCE_QR_VERSION;
}

export function buildAttendanceQrPayload(rut: string): AttendanceQrPayload {
  return {
    type: ATTENDANCE_QR_TYPE,
    rut,
    v: ATTENDANCE_QR_VERSION,
  };
}

export function parseAttendanceQrPayload(input: string): AttendanceQrPayload | null {
  try {
    const value: unknown = JSON.parse(input);
    if (!value || typeof value !== "object") return null;

    const payload = value as Record<string, unknown>;
    if (
      payload.type !== ATTENDANCE_QR_TYPE ||
      payload.v !== ATTENDANCE_QR_VERSION ||
      typeof payload.rut !== "string" ||
      payload.rut.trim().length === 0
    ) {
      return null;
    }

    return buildAttendanceQrPayload(payload.rut);
  } catch {
    return null;
  }
}
