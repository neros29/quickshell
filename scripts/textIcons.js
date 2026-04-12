

function getIcon(percentage, icons) {
    let index = icons.length * (percentage / 100)
    return icons[index]
}
