import { Controller } from "@hotwired/stimulus";

// Filters a list by name while you type
export default class extends Controller {
  static targets = ["input", "item"];

  filter() {
    const query = this.inputTarget.value.toLowerCase();

    this.itemTargets.forEach((item) => {
      const name = item.dataset.name.toLowerCase();
      item.hidden = !name.includes(query);
    });
  }
}
