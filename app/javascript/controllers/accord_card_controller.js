import { Controller } from "@hotwired/stimulus";

// Gets what is inside an accord when you hover over its name. The card is shown and hidden in CSS.
export default class extends Controller {
  static targets = ["select", "card"];

  async load() {
    const versionId = this.selectTarget.value;

    if (versionId === "") {
      this.cardTarget.innerHTML = "";
    } else {
      const response = await fetch(`/versions/${versionId}/summary`);
      const html = await response.text();
      this.cardTarget.innerHTML = html;
    }
  }
}
