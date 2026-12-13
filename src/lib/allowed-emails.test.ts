import { describe, expect, it } from "vitest";
import { isEmailAllowed, parseAllowedEmails } from "./allowed-emails";

describe("allowed emails", () => {
  it("parses a comma-separated list, trimmed and lower-cased", () => {
    expect(parseAllowedEmails(" A@x.com, b@Y.com ,,")).toEqual(["a@x.com", "b@y.com"]);
  });

  it("allows everyone when the list is unset or empty", () => {
    expect(isEmailAllowed("anyone@x.com", undefined)).toBe(true);
    expect(isEmailAllowed(null, "")).toBe(true);
  });

  it("allows only listed emails, ignoring case", () => {
    const list = "a@x.com,b@y.com";
    expect(isEmailAllowed("A@X.com", list)).toBe(true);
    expect(isEmailAllowed("c@z.com", list)).toBe(false);
  });

  it("rejects a user without an email when a list is set", () => {
    expect(isEmailAllowed(null, "a@x.com")).toBe(false);
    expect(isEmailAllowed(undefined, "a@x.com")).toBe(false);
  });
});
