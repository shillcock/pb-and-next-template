import { beforeEach, describe, expect, mock, test } from "bun:test";
import type { RecordModel } from "pocketbase";
import { useAuthStore } from "./auth-store";

const mockUser: RecordModel = {
  id: "test-user-id",
  username: "testuser",
  email: "test@example.com",
  created: "2024-01-01",
  updated: "2024-01-01",
  collectionId: "users",
  collectionName: "users",
};

mock.module("~/lib/pb", () => ({
  default: {
    authStore: {
      isValid: false,
      record: null,
      clear: mock(() => {}),
    },
    collection: mock(() => ({
      authWithPassword: mock(async () => ({
        record: mockUser,
        token: "mock-token",
      })),
    })),
  },
}));

describe("useAuthStore", () => {
  beforeEach(() => {
    const store = useAuthStore.getState();
    store.logout();
  });

  test("initial state is unauthenticated", () => {
    const state = useAuthStore.getState();
    expect(state.user).toBe(null);
    expect(state.isAuthenticated).toBe(false);
    expect(state.isLoading).toBe(true);
  });

  test("login updates state on success", async () => {
    const state = useAuthStore.getState();
    await state.login("testuser", "testpass");

    const updatedState = useAuthStore.getState();
    expect(updatedState.user).toEqual(mockUser);
    expect(updatedState.isAuthenticated).toBe(true);
  });

  test("logout clears state", () => {
    const state = useAuthStore.getState();
    state.logout();

    const updatedState = useAuthStore.getState();
    expect(updatedState.user).toBe(null);
    expect(updatedState.isAuthenticated).toBe(false);
  });
});
