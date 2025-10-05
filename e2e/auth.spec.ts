import { expect, test } from "@playwright/test";

test.describe("Authentication Flow", () => {
  test("should redirect to login page when not authenticated", async ({
    page,
  }) => {
    await page.goto("/dashboard");
    await expect(page).toHaveURL("/login");
  });

  test("should show validation errors for empty fields", async ({ page }) => {
    await page.goto("/login");

    await page.click('button[type="submit"]');

    await expect(page.getByText("Username is required")).toBeVisible();
    await expect(page.getByText("Password is required")).toBeVisible();
  });

  test("should show error for invalid credentials", async ({ page }) => {
    await page.goto("/login");

    await page.fill('input[type="text"]', "invaliduser");
    await page.fill('input[type="password"]', "invalidpass");
    await page.click('button[type="submit"]');

    await expect(page.getByText("Invalid username or password")).toBeVisible();
  });

  test("should login successfully with valid credentials", async ({ page }) => {
    await page.goto("/login");

    await page.fill('input[type="text"]', "testuser");
    await page.fill('input[type="password"]', "testpass123");
    await page.click('button[type="submit"]');

    await expect(page).toHaveURL("/dashboard");
  });

  test("should logout successfully", async ({ page }) => {
    await page.goto("/login");

    await page.fill('input[type="text"]', "testuser");
    await page.fill('input[type="password"]', "testpass123");
    await page.click('button[type="submit"]');

    await expect(page).toHaveURL("/dashboard");

    await page.click('button:has-text("Logout")');

    await expect(page).toHaveURL("/login");
  });
});
