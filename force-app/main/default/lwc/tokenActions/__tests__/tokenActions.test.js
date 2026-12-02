import { createElement } from "lwc";
import TokenActions from "c/tokenActions";
import createToken from "@salesforce/apex/TokenController.createToken";
import revokeToken from "@salesforce/apex/TokenController.revokeToken";

// Mock the Apex methods so the component can be instantiated in isolation.
jest.mock(
  "@salesforce/apex/TokenController.createToken",
  () => ({ default: jest.fn() }),
  { virtual: true }
);
jest.mock(
  "@salesforce/apex/TokenController.revokeToken",
  () => ({ default: jest.fn() }),
  { virtual: true }
);

describe("c-token-actions", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  function createComponent(props = {}) {
    const element = createElement("c-token-actions", { is: TokenActions });
    Object.assign(element, props);
    document.body.appendChild(element);
    return element;
  }

  // Resolve the Apex promise chain plus the subsequent reactive re-render.
  function flushPromises() {
    return Promise.resolve().then(() => Promise.resolve());
  }

  function getInputs(element) {
    return element.shadowRoot.querySelectorAll("lightning-input");
  }

  function setInput(input, value) {
    input.value = value;
    input.dispatchEvent(new CustomEvent("change", { detail: { value } }));
  }

  function getButton(element, variant) {
    return Array.from(
      element.shadowRoot.querySelectorAll("lightning-button")
    ).find((b) => b.variant === variant);
  }

  // ---------------------------------------------------------------------
  // Accessibility assertions (the subject of this work item)
  // ---------------------------------------------------------------------
  describe("accessibility", () => {
    it("marks the Token Value input as required (WCAG 1.3.1 / 3.3.2)", () => {
      const element = createComponent();
      const tokenValueInput = getInputs(element)[0];
      expect(tokenValueInput.label).toBe("Token Value");
      expect(tokenValueInput.required).toBe(true);
    });

    it("does not mark the Expiry Date input as required", () => {
      const element = createComponent();
      const expiryInput = getInputs(element)[1];
      expect(expiryInput.label).toBe("Expiry Date");
      expect(expiryInput.required).toBeFalsy();
    });

    it("uses h3 sub-section headings and no h2 (WCAG 1.3.1 / 2.4.6)", () => {
      const element = createComponent({ tokenId: "a00000000000001" });
      const h3s = element.shadowRoot.querySelectorAll("h3");
      const h2s = element.shadowRoot.querySelectorAll("h2");
      const headingText = Array.from(h3s).map((h) => h.textContent.trim());
      expect(headingText).toContain("Create Token");
      expect(headingText).toContain("Revoke Token");
      expect(h2s.length).toBe(0);
    });

    it("renders an aria-live polite assistive-text region (WCAG 4.1.3)", () => {
      const element = createComponent();
      const liveRegion = element.shadowRoot.querySelector(
        '[aria-live="polite"]'
      );
      expect(liveRegion).not.toBeNull();
      expect(liveRegion.classList).toContain("slds-assistive-text");
      expect(liveRegion.textContent.trim()).toBe("");
    });

    it("announces the in-progress message while creating", () => {
      createToken.mockImplementation(() => new Promise(() => {}));
      const element = createComponent();
      setInput(getInputs(element)[0], "my-token");
      getButton(element, "brand").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        const liveRegion = element.shadowRoot.querySelector(
          '[aria-live="polite"]'
        );
        expect(liveRegion.textContent).toContain("Creating token");
      });
    });

    it("announces the in-progress message while revoking", () => {
      revokeToken.mockImplementation(() => new Promise(() => {}));
      const element = createComponent({ tokenId: "a00000000000001" });
      getButton(element, "destructive").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        const liveRegion = element.shadowRoot.querySelector(
          '[aria-live="polite"]'
        );
        expect(liveRegion.textContent).toContain("Revoking token");
      });
    });
  });

  // ---------------------------------------------------------------------
  // Behavioural coverage of the component handlers
  // ---------------------------------------------------------------------
  describe("create token", () => {
    it("blocks submission and does not call Apex when value is empty", () => {
      const element = createComponent();
      getButton(element, "brand").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        expect(createToken).not.toHaveBeenCalled();
      });
    });

    it("calls Apex with converted expiry and fires tokencreated on success", () => {
      createToken.mockResolvedValue("tok-123");
      const element = createComponent();
      const handler = jest.fn();
      element.addEventListener("tokencreated", handler);

      setInput(getInputs(element)[0], "secret-value");
      setInput(getInputs(element)[1], "2026-01-01T10:30");
      getButton(element, "brand").dispatchEvent(new CustomEvent("click"));

      return flushPromises().then(() => {
        expect(createToken).toHaveBeenCalledWith({
          value: "secret-value",
          expiryDate: "2026-01-01 10:30:00"
        });
        expect(handler).toHaveBeenCalled();
        expect(handler.mock.calls[0][0].detail.id).toBe("tok-123");
        // Region cleared after completion.
        const liveRegion = element.shadowRoot.querySelector(
          '[aria-live="polite"]'
        );
        expect(liveRegion.textContent.trim()).toBe("");
      });
    });

    it("passes empty expiry through when no expiry is provided", () => {
      createToken.mockResolvedValue("tok-456");
      const element = createComponent();
      setInput(getInputs(element)[0], "secret-value");
      getButton(element, "brand").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        expect(createToken).toHaveBeenCalledWith({
          value: "secret-value",
          expiryDate: ""
        });
      });
    });

    it("recovers from a create error without throwing", () => {
      createToken.mockRejectedValue({ body: { message: "boom" } });
      const element = createComponent();
      setInput(getInputs(element)[0], "secret-value");
      getButton(element, "brand").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        const liveRegion = element.shadowRoot.querySelector(
          '[aria-live="polite"]'
        );
        expect(liveRegion.textContent.trim()).toBe("");
      });
    });
  });

  describe("revoke token", () => {
    it("fires tokenrevoked on success", () => {
      revokeToken.mockResolvedValue();
      const element = createComponent({ tokenId: "a00000000000001" });
      const handler = jest.fn();
      element.addEventListener("tokenrevoked", handler);

      getButton(element, "destructive").dispatchEvent(new CustomEvent("click"));

      return flushPromises().then(() => {
        expect(revokeToken).toHaveBeenCalledWith({
          tokenId: "a00000000000001"
        });
        expect(handler).toHaveBeenCalled();
        expect(handler.mock.calls[0][0].detail.id).toBe("a00000000000001");
      });
    });

    it("recovers from a revoke error without throwing", () => {
      revokeToken.mockRejectedValue("network failure");
      const element = createComponent({ tokenId: "a00000000000001" });
      getButton(element, "destructive").dispatchEvent(new CustomEvent("click"));
      return flushPromises().then(() => {
        const liveRegion = element.shadowRoot.querySelector(
          '[aria-live="polite"]'
        );
        expect(liveRegion.textContent.trim()).toBe("");
      });
    });
  });
});
