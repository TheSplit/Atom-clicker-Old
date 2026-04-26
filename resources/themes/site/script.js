let steath = document.querySelector(".steath")

function shake(element) {
    if (!element.classList.contains("shake")) {
    element.classList.add("shake")
    setTimeout(() => {
        element.classList.remove("shake")
      }, 200)
    }
}

steath.addEventListener("click", () => {
    shake(steath)
})

