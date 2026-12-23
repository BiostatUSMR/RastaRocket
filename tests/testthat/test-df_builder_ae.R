test_that("df_builder_ae, plot_dumbell, and plot_volcano handle factor PTs with NA", {
  df_pat_grp <- data.frame(
    USUBJID = paste0("ID_", 1:10),
    RDGRPNAME = c(rep("A", 5), rep("B", 5))
  )
  df_pat_llt <- data.frame(
    USUBJID = c("ID_1", "ID_6"),
    EINUM = c(1, 1),
    EILLTN = factor(c("l1", "l2")),
    EIPTN = factor(c("Arrhythmia", NA)),
    EISOCPN = factor(c("Cardiac Disorders", NA))
  )

  expect_warning(
    df_all <- RastaRocket::df_builder_ae(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt),
    "Missing data are replaced"
  )
  expect_true("unknown" %in% as.character(df_all$pt))
  expect_false(anyNA(df_all$pt))

  expect_warning(
    p_dumbell <- RastaRocket::plot_dumbell(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt),
    "Missing data are replaced"
  )
  expect_no_error(ggplot2::ggplot_build(p_dumbell))

  expect_warning(
    p_volcano <- RastaRocket::plot_volcano(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt),
    "Missing data are replaced"
  )
  expect_no_error(ggplot2::ggplot_build(p_volcano))
})

test_that("df_builder_ae, plot_dumbell, and plot_volcano handle a single group without row mismatch", {
  df_pat_grp <- data.frame(
    USUBJID = paste0("ID_", 1:5),
    RDGRPNAME = rep("A", 5)
  )
  df_pat_llt <- data.frame(
    USUBJID = c("ID_1", "ID_2"),
    EINUM = c(1, 1),
    EILLTN = c("l1", "l2"),
    EIPTN = c("Arrhythmia", "Pneumonia"),
    EISOCPN = c("Cardiac Disorders", "Infections")
  )

  df_all <- RastaRocket::df_builder_ae(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  rd_rows <- df_all[df_all$facet == "Risk difference with 95% CI", ]
  expect_equal(nrow(rd_rows), 2)
  expect_true(all(is.na(rd_rows$RD)))
  expect_true(all(is.na(rd_rows$CIinf)))
  expect_true(all(is.na(rd_rows$CIsup)))
  expect_true(all(is.na(rd_rows$p_val)))

  p_dumbell <- RastaRocket::plot_dumbell(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  expect_no_error(ggplot2::ggplot_build(p_dumbell))

  p_volcano <- RastaRocket::plot_volcano(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  expect_no_error(ggplot2::ggplot_build(p_volcano))
})

test_that("plot_dumbell and plot_volcano handle PTs with zero or 100% incidence across groups", {
  df_pat_grp <- data.frame(
    USUBJID = paste0("ID_", 1:10),
    RDGRPNAME = c(rep("A", 5), rep("B", 5))
  )
  df_pat_llt <- data.frame(
    USUBJID = c(paste0("ID_", 1:10), "ID_1", "ID_99"),
    EINUM = c(rep(1, 10), 2, 1),
    EILLTN = c(rep("l1", 10), "l2", "l3"),
    EIPTN = c(rep("AllBoth", 10), "OnlyA", "Unmatched"),
    EISOCPN = c(rep("SOC1", 10), "SOC1", "SOC2")
  )

  df_all <- RastaRocket::df_builder_ae(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  rd_only_a <- df_all[df_all$facet == "Risk difference with 95% CI" & df_all$pt == "OnlyA", ]
  expected_rd <- RastaRocket::riskdifference(a = 1, N1 = 5, b = 0, N0 = 5)
  expect_equal(rd_only_a$RD, expected_rd$estimate)
  expect_equal(rd_only_a$CIinf, expected_rd$conf.int[1])
  expect_equal(rd_only_a$CIsup, expected_rd$conf.int[2])
  expect_equal(rd_only_a$p_val, expected_rd$p.value)

  p_dumbell <- RastaRocket::plot_dumbell(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  expect_no_error(ggplot2::ggplot_build(p_dumbell))

  p_volcano <- RastaRocket::plot_volcano(df_pat_grp = df_pat_grp, df_pat_llt = df_pat_llt)
  expect_no_error(ggplot2::ggplot_build(p_volcano))
})
