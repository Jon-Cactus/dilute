import { Controller } from "@hotwired/stimulus";
import Sortable from "sortablejs";
import { sendToServer } from "lib/server";

// The formula sheet. Each change is sent to the server, which sends back all the calculated numbers.
// The calculations are in app/models/version.rb and app/models/formula_item.rb
export default class extends Controller {
  static targets = ["section", "totalWeight", "concentrateWeight", "concentration", "warnings"];

  static values = { sortUrl: String };

  connect() {
    this.sectionTargets.forEach((section) => {
      new Sortable(section, {
        group: section.dataset.group, // rows can move between the sections of the same group
        handle: ".row-handle",
        ghostClass: "dragging",
        animation: 150,
        onEnd: (event) => this.saveOrder(event.to)
      });
    });
  }

  async updateItem(event) {
    const input = event.currentTarget;
    const row = input.closest("tr");
    let value = input.value;

    if (input.type === "checkbox") {
      value = input.checked;
    } else if (input.inputMode === "decimal") {
      value = value.replace(",", ".");
    }

    const formData = new FormData();
    formData.append(input.name, value);
    const data = await sendToServer(row.dataset.url, "PATCH", formData);

    if (data) {
      input.classList.remove("is-invalid");
      this.showResults(data);
      this.showDilution(row, data);
    } else {
      input.classList.add("is-invalid");
    }
  }

  async removeItem(event) {
    const row = event.currentTarget.closest("tr");
    if (!window.confirm("Remove this row from the formula?")) return;

    const data = await sendToServer(row.dataset.url, "DELETE");
    if (data) {
      row.remove();
      this.showResults(data);
    }
  }

  async saveOrder(section) {
    const formData = new FormData();
    formData.append("section", section.dataset.section);
    section.querySelectorAll("tr").forEach((row) => {
      formData.append("ids[]", row.dataset.id);
    });

    const data = await sendToServer(this.sortUrlValue, "PATCH", formData);
    if (data) this.showResults(data);
  }

  // Enter moves to the same column in the next row, like in a spreadsheet
  goDown(event) {
    event.preventDefault();
    const input = event.currentTarget;
    const column = Array.from(this.element.querySelectorAll(`[name="${input.name}"]`));
    const nextInput = column[column.indexOf(input) + 1];

    if (nextInput) {
      nextInput.select();
    } else {
      input.blur();
    }
  }

  // ----- Showing the results -----

  showResults(data) {
    this.totalWeightTarget.innerText = data.total_weight;
    this.concentrateWeightTarget.innerText = data.concentrate_weight;
    this.concentrationTarget.innerText = data.concentration;
    this.warningsTarget.innerHTML = data.warnings_html;

    data.sections.forEach((section) => {
      this.fillCells(document.getElementById(`totals-${section.name}`), section.cells);
    });

    data.items.forEach((item) => {
      const row = document.getElementById(`formula-item-${item.id}`);
      if (row) {
        this.fillCells(row, item.cells);
        const limit = row.querySelector(".cell-limit");
        limit.innerText = item.max_allowed;
        limit.title = item.ifra_note;
        limit.classList.toggle("over-limit", item.over_limit);
      }
    });
  }

  // Each calculated cell has the name of its number in data-cell
  fillCells(row, cells) {
    Object.keys(cells).forEach((name) => {
      row.querySelectorAll(`[data-cell="${name}"]`).forEach((cell) => {
        cell.innerText = cells[name];
      });
    });
  }

  // Typing the alcohol changes the material, and choosing an accord changes both
  showDilution(row, data) {
    const item = data.items.find((element) => element.id === Number(row.dataset.id));
    row.querySelector("[name='formula_item[dilution]']").value = item.dilution;
    row.querySelector("[name='formula_item[alcohol]']").value = item.alcohol;
  }
}
