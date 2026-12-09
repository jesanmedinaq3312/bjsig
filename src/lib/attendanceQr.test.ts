import { describe, expect, it } from "vitest";
import {
  ATTENDANCE_QR_TYPE,
  ATTENDANCE_QR_VERSION,
  buildAttendanceQrPayload,
  parseAttendanceQrPayload,
} from "@/lib/attendanceQr";

describe("attendance QR contract", () => {
  it("builds a minimal payload without personal name data", () => {
    expect(buildAttendanceQrPayload("12.345.678-9")).toEqual({
      type: ATTENDANCE_QR_TYPE,
      rut: "12.345.678-9",
      v: ATTENDANCE_QR_VERSION,
    });
  });

  it.each([
    ["wrong type", { type: "OTHER", rut: "12.345.678-9", v: 1 }],
    ["wrong version", { type: ATTENDANCE_QR_TYPE, rut: "12.345.678-9", v: 2 }],
    ["missing rut", { type: ATTENDANCE_QR_TYPE, v: 1 }],
    ["empty rut", { type: ATTENDANCE_QR_TYPE, rut: " ", v: 1 }],
    ["non-object", [ATTENDANCE_QR_TYPE, "12.345.678-9", 1]],
  ])("rejects %s", (_label, value) => {
    expect(parseAttendanceQrPayload(JSON.stringify(value))).toBeNull();
  });

  it("normalizes the accepted shape and ignores extra untrusted fields", () => {
    expect(
      parseAttendanceQrPayload(
        JSON.stringify({
          type: ATTENDANCE_QR_TYPE,
          rut: "12.345.678-9",
          v: ATTENDANCE_QR_VERSION,
          name: "Injected name should not be trusted",
        }),
      ),
    ).toEqual(buildAttendanceQrPayload("12.345.678-9"));
  });
});
