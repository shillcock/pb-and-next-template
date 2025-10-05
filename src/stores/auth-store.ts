import type { RecordModel } from "pocketbase";
import { create } from "zustand";
import pb from "~/lib/pb";

interface AuthState {
  user: RecordModel | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (username: string, password: string) => Promise<void>;
  logout: () => void;
  checkAuth: () => void;
}

export const useAuthStore = create<AuthState>((set) => ({
  user: null,
  isAuthenticated: false,
  isLoading: true,

  checkAuth: () => {
    const isValid = pb.authStore.isValid;
    const user = pb.authStore.record;
    set({ user, isAuthenticated: isValid, isLoading: false });
  },

  login: async (username: string, password: string) => {
    try {
      const authData = await pb
        .collection("users")
        .authWithPassword(username, password);
      set({ user: authData.record, isAuthenticated: true });
    } catch (error) {
      set({ user: null, isAuthenticated: false });
      throw error;
    }
  },

  logout: () => {
    pb.authStore.clear();
    set({ user: null, isAuthenticated: false });
  },
}));
