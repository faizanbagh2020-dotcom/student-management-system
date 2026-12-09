// Add your application JavaScript here.
document.addEventListener("DOMContentLoaded", function () {

    // Search table records
    const search = document.getElementById("tableSearch");
    const table = document.getElementById("dataTable");

    if (search && table) {
        search.addEventListener("input", function () {
            const value = search.value.toLowerCase();
            const rows = table.querySelectorAll("tbody tr");

            rows.forEach(function (row) {
                row.style.display = row.innerText.toLowerCase().includes(value)
                    ? ""
                    : "none";
            });
        });
    }

});