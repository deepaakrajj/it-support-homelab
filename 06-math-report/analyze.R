d <- read.delim("equipment.tsv", stringsAsFactors = FALSE)
d$status <- factor(d$status, levels = c("available", "checked_out"))
tab <- table(d$category, d$status)

png("equipment_chart.png", width = 1000, height = 600, res = 120)
par(mar = c(5, 5, 4, 2))
barplot(t(tab), beside = TRUE, col = c("#2e7d32", "#f9a825"),
        legend.text = c("Available", "Checked out"),
        args.legend = list(x = "topright", bty = "n"),
        main = "Lab Equipment by Category and Status",
        ylab = "Count", las = 1, ylim = c(0, max(tab) + 1))
invisible(dev.off())

rows <- sprintf("%s & %d & %d \\\\", rownames(tab), tab[, "available"], tab[, "checked_out"])
writeLines(c("\\begin{tabular}{lrr}", "\\toprule",
             "Category & Available & Checked out \\\\", "\\midrule",
             rows, "\\midrule",
             sprintf("\\textbf{Total} & %d & %d \\\\", sum(tab[, "available"]), sum(tab[, "checked_out"])),
             "\\bottomrule", "\\end{tabular}"), "summary_table.tex")

n   <- nrow(d)
out <- sum(d$status == "checked_out")
u   <- round(100 * out / n, 1)
writeLines(sprintf("\\newcommand{\\TotalItems}{%d}\n\\newcommand{\\CheckedOut}{%d}\n\\newcommand{\\Utilization}{%.1f}", n, out, u),
           "stats.tex")

cat(sprintf("Items: %d | Checked out: %d | Utilization: %.1f%%\n", n, out, u))
print(tab)
