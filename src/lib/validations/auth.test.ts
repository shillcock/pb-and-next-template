import { describe, expect, test } from "bun:test";
import { loginSchema } from "./auth";

describe("loginSchema", () => {
  test("validates correct login data", () => {
    const validData = {
      username: "testuser",
      password: "testpass123",
    };

    const result = loginSchema.safeParse(validData);
    expect(result.success).toBe(true);
  });

  test("rejects empty username", () => {
    const invalidData = {
      username: "",
      password: "testpass123",
    };

    const result = loginSchema.safeParse(invalidData);
    expect(result.success).toBe(false);
    if (!result.success) {
      expect(result.error.issues[0].message).toBe("Username is required");
    }
  });

  test("rejects empty password", () => {
    const invalidData = {
      username: "testuser",
      password: "",
    };

    const result = loginSchema.safeParse(invalidData);
    expect(result.success).toBe(false);
    if (!result.success) {
      expect(result.error.issues[0].message).toBe("Password is required");
    }
  });

  test("rejects missing fields", () => {
    const result = loginSchema.safeParse({});
    expect(result.success).toBe(false);
  });
});
