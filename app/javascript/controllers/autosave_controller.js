import { Controller } from "@hotwired/stimulus";
import { sendToServer } from "lib/server";

// Saves a form when one of its fields changes, without a submit button
export default class extends Controller {
  save() {
    clearTimeout(this.timeout);
    sendToServer(this.element.action, "PATCH", new FormData(this.element));
  }

  // For long texts: waits until you stop typing
  saveSoon() {
    clearTimeout(this.timeout);
    this.timeout = setTimeout(() => this.save(), 800);
  }
}
