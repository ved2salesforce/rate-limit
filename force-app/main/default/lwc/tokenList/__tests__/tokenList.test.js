import { createElement } from "lwc";
import TokenList from "c/tokenList";
import getActiveTokens from "@salesforce/apex/TokenController.getActiveTokens";

// Mock the Apex wire adapter so we can emit data and error states.
jest.mock(
  "@salesforce/apex/TokenController.getActiveTokens",
  () => {
    const { createApexTestWireAdapter } = require("@salesforce/sfdx-lwc-jest");
    return {
      default: createApexTestWireAdapter(jest.fn())
    };
  },
  { virtual: true }
);

const MOCK_TOKENS = [
  {
    id: "a01",
    Name: "Token A",
    Value__c: "abc123",
    ExpiryDate__c: "2030-01-01T00:00:00.000Z",
    Status__c: "Active"
  }
];

describe("c-token-list", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  function createComponent() {
    const element = createElement("c-token-list", { is: TokenList });
    document.body.appendChild(element);
    return element;
  }

  it('renders the error container with role="alert" when the wire returns an error', async () => {
    const element = createComponent();

    // Emit an error from the wire adapter.
    getActiveTokens.error({ body: { message: "Failed to load tokens" } });
    await Promise.resolve();

    const errorDiv = element.shadowRoot.querySelector(
      "div.slds-text-color_error"
    );
    expect(errorDiv).not.toBeNull();
    // Finding 1 / WCAG 4.1.3: error must be exposed as an ARIA alert region.
    expect(errorDiv.getAttribute("role")).toBe("alert");
  });

  it("renders the datatable with an accessible name via aria-label", async () => {
    const element = createComponent();

    // Emit data so the datatable branch renders.
    getActiveTokens.emit(MOCK_TOKENS);
    await Promise.resolve();

    const datatable = element.shadowRoot.querySelector("lightning-datatable");
    expect(datatable).not.toBeNull();
    // Finding 2 / WCAG 1.3.1: datatable must have a programmatic accessible name.
    expect(datatable.getAttribute("aria-label")).toBe("Active Tokens");
  });

  it("does not render the error region when data loads successfully", async () => {
    const element = createComponent();

    getActiveTokens.emit(MOCK_TOKENS);
    await Promise.resolve();

    const errorDiv = element.shadowRoot.querySelector(
      "div.slds-text-color_error"
    );
    expect(errorDiv).toBeNull();
  });
});
