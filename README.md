# rk.data.wrangling: Tidy Data Manipulation for RKWard

![Version](https://img.shields.io/badge/Version-0.2.0-blue.svg)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
![RKWard](https://img.shields.io/badge/Platform-RKWard-green)
[![R Linter](https://github.com/AlfCano/rk.data.wrangling/actions/workflows/lintr.yml/badge.svg)](https://github.com/AlfCano/rk.data.wrangling/actions/workflows/lintr.yml)
![AI Gemini](https://img.shields.io/badge/AI-Gemini-4285F4?logo=googlegemini&logoColor=white)

**rk.data.wrangling** brings modern, tidy data manipulation workflows to the RKWard GUI. Powered by `dplyr` and `stringr`, it enables users to perform batch transformations, multi-variable recoding, row-wise composite scoring, and memory-safe factor-to-numeric parsing through intuitive point-and-click dialogs—generating clean, standard R code without requiring manual scripting.

---

## 🚀 What's New in Version 0.2.0

*   **New Component — Factor to Numeric:** Bulk-extracts numbers from factor/character columns via `{stringr}` by parsing strictly on `levels(x)` (or `unique()` for character) and mapping back via integer indices—avoiding full-column string coercion on multi-million-row datasets. Supports *First* / *Last* / *Extract ALL & join* modes, optional stop delimiters, comma/`$` cleaning, negative signs, custom regex rules for `0` and `NA`, and `integer` (half RAM) / `numeric` / `character` outputs while keeping `label` and `.rk.meta`.
*   **Auto-Focus Data Frame Selection:** Added a `Data frame` varslot with `rk.XML.logic` auto-focus across all four plugins so variable selectors automatically display only the columns of the selected dataset.
*   **Column-Filtered 50-Row Previews:** Redesigned previews across all four tools to subset `head(df[, working_cols], 50)` *before* computing, displaying only old and new working columns (even when overwriting in place).
*   **Batch Transform Dependency Fix:** Added `require(dplyr)` to the *Batch Transform* skeleton (`js = list(require = "dplyr")`) to fix missing `%>%` pipe errors on fresh R sessions, and added `stringr` to package dependencies.
*   **Updated Translations:** Added Spanish, French, German, and Brazilian Portuguese translations for *Factor to Numeric*, Auto-Focus, and updated preview notes.

## 🚀 What's New in Version 0.1.8

*   **Expanded Composite Score Methods:** Added nine new row-wise aggregation options to *Create Composite Score*, including Range (`Max - Min`), Interquartile Range (`IQR`), Coefficient of Variation (`SD / Mean`), Geometric Mean, Product, Count Missing (`N NAs`), Proportion Valid (`0 to 1`), and First Non-Missing (`dplyr::coalesce`).
*   **Custom Row-Wise Functions:** Added a `"Custom row function..."` mode (via `apply(..., 1, ...)`, where `x` represents each row's vector of selected items) for custom rules such as threshold counts (`function(x) sum(x >= 4, na.rm = TRUE)`) or weighted averages.
*   **Dynamic Settings UI:** Connected `rk.XML.logic` (`rk.XML.convert` / `rk.XML.connect`) so the custom function input and examples stay hidden until `"Custom row function..."` is selected.
*   **Backtick Name Safety:** Added backtick quoting around selected items and the output variable name in *Create Composite Score* to safely handle column names with spaces or special characters.

<details>
<summary>📜 Previous Release Notes (v0.1.1 – v0.1.7)</summary>

*   **v0.1.7:** Robust factor/character-to-numeric coercion in *Batch Recode*, smart `NA` type routing (`NA_character_` / `NA_real_`), and suppressed harmless coercion warnings while keeping `label` / `.rk.meta` attributes.
*   **v0.1.6:** Fixed a JS `ReferenceError` and restored `dplyr::group_by()` / `ungroup()` support in *Batch Transform*; cleaned duplicated code blocks.
*   **v0.1.5:** Preserved `label` and `.rk.meta` variable attributes across recoding and factor conversions.
*   **v0.1.4:** Wrapped all variable names in backticks (`` ` ``) to support reserved symbols (e.g., `filter_$`), smart `NA` string handling in *Batch Recode*, and localized missing-value guidance.
*   **v0.1.3:** Resolved strict `dplyr::case_match()` type errors when recoding factor variables.
*   **v0.1.2:** Fixed object escaping for complex paths (e.g., `survey_list[["score"]]`) in *Create Composite Score* and separated internal vs. user output names.
*   **v0.1.1:** Added support for variable names with spaces/special characters and mixed text/numeric inputs in the recode grid.

</details>

---

## ✨ Features

### 1. Batch Transform Variables
*   **Multi-Column Operations:** Apply built-in functions (`log`, `log10`, `exp`, `sqrt`, `abs`, `scale`, `mean`, `median`, `sum`, `sd`, `var`, `min`, `max`, `as.numeric`, `as.factor`) or custom functions (`function(x) ...`) across multiple variables simultaneously using `dplyr::across()`.
*   **Grouped Calculations:** Optionally compute statistics per group (`dplyr::group_by()`) and append them back to the dataset.
*   **Smart Naming:** Customize output names with glue syntax (`{.col}_{.fn}`), or leave empty to overwrite original columns inside the saved data frame.
*   **NA Handling:** Toggle `na.rm = TRUE` for summary functions with one click.

### 2. Batch Recode Variables
*   **Spreadsheet Mapping Grid:** Define recoding rules (`Old Value` -> `New Value`) in an interactive matrix.
*   **Type-Safe `case_match()` Engine:** Handles Numeric/Integer and Character/Factor inputs and outputs cleanly, including explicit `NA` matching and conversion.
*   **Fallback Behavior:** Choose what happens to unmatched values: copy originals, set to `NA`, or assign a custom fallback value.
*   **Metadata Preservation:** Automatically retains RKWard `.rk.meta` and `label` attributes on recoded columns.

### 3. Create Composite Score
*   **Row-Wise Aggregation:** Compute subject-level scores across multiple selected items (e.g., psychometric scales, survey batteries, or multi-column coalescing).
*   **Supported Methods:** Mean, Sum, Median, Min, Max, Range, IQR, SD, Variance, Coefficient of Variation, Geometric Mean, Product, Count Valid, Count Missing, Proportion Valid, First Non-Missing (`dplyr::coalesce`), and Custom Row Functions (`function(x) ...`).
*   **Output Flexibility:** Append the new score to the full dataset (`mutate`) or output only the new variable (`transmute`), with optional `na.rm = TRUE`.

### 4. Factor to Numeric
*   **Memory-Safe `levels()` Engine:** Evaluates `{stringr}` patterns only on unique `levels(x)` (or `unique()` strings), making it safe for multi-million-row census/survey datasets.
*   **Flexible Extraction:** Extract the **First** match, **Last** match, or **Extract ALL numbers & join** into a delimited text column, with an optional **stop delimiter** (e.g., `(` or space).
*   **Domain-Aware Cleaning:** Strips thousand commas and `$` symbols (`$175,000**` -> `175000`), allows negative numbers, and maps custom regex labels to `0` (e.g., `Less than 1|less than one year`) or `NA` (e.g., `Missing|Refused|999`).
*   **RAM-Friendly Output:** Outputs `integer` (half RAM), `numeric`, or `character`, preserving `.rk.meta` and `label` attributes.

### 🛡️ Universal Features
*   **Auto-Focus & Live Preview:** All four plugins auto-focus on the selected `Data frame` and include a `Preview data` panel limited to 50 rows and working columns only (old & new).
*   **Non-Destructive by Default:** Saves outputs into new workspace objects (`data_tr`, `data_rec`, `data_score`, `data_num`) unless you explicitly choose to overwrite.
*   **Internationalization:** Fully localized interface available in:
    *   🇺🇸 **English** (Default)
    *   🇪🇸 **Spanish** (`es`)
    *   🇫🇷 **French** (`fr`)
    *   🇩🇪 **German** (`de`)
    *   🇧🇷 **Portuguese (Brazil)** (`pt_BR`)

---

## 📦 Installation

### Option 1: From R-Universe (Recommended)
Run the following in the RKWard R Console:

```R
install.packages(
  "rk.data.wrangling",
  repos = c("https://alfcano.r-universe.dev", "https://cloud.r-project.org")
)
```

### Option 2: From GitHub (`remotes`)
```R
# install.packages("remotes")
local({
  require(remotes)
  install_github("AlfCano/rk.data.wrangling", force = TRUE)
})
```

Restart RKWard after installation to load the new menu entries.

---

## 💻 Usage & Quick Examples

Once installed, all tools are located under:

**`Data` -> `Data Wrangling`**

### 1. Batch Transform (Grouped Standardization)
1. Load sample data: `data(iris)`
2. Open **Data > Data Wrangling > Batch Transform**.
3. Select `Sepal.Length` and `Petal.Length` in **Variables to transform**, and `Species` in **Grouping variable(s)**.
4. In **Transformation**, choose **Standardize (`scale`)**.
5. Click **Preview data**, then **Submit** to create `data_tr`.

### 2. Batch Recode (Mapping Text Labels to `NA` and Numeric)
1. Create a sample factor:
   ```R
   survey_df <- data.frame(
     income = factor(c("12000", "18500", "N.I.U.", "Missing", "24000"))
   )
   ```
2. Open **Data > Data Wrangling > Batch Recode**.
3. Select `income` in **Variables to recode**.
4. In **Recode Rules**: set **Input Data Type** to `Character / Factor`, and enter `N.I.U.` -> `NA` and `Missing` -> `NA` in the grid (keep **Unmatched values** as `Copy original values`).
5. In **Output Options**: set **Output Data Type** to `Numeric / Integer` and click **Submit**.

### 3. Create Composite Score (Custom Threshold Count)
1. Create sample scale data:
   ```R
   test_scores <- data.frame(
     item_1 = c(5, 2, NA, 4, 1),
     item_2 = c(4, 3, 5, NA, 2),
     `item 3` = c(5, NA, 4, 4, 3),
     check.names = FALSE
   )
   ```
2. Open **Data > Data Wrangling > Create Composite Score**.
3. Select `item_1`, `item_2`, and `item 3`.
4. In **Settings**, choose **Custom row function...** and enter:
   ```r
   function(x) sum(x >= 4, na.rm = TRUE)
   ```
5. Click **Preview data** (`3, 0, 2, 2, 0`), name the new variable `items_high`, and click **Submit**.

### 4. Factor to Numeric (Bulk Census / Survey Cleanup)
1. Create a messy labeled factor dataset:
   ```R
   census_df <- data.frame(
     age     = factor(c("Less than 1 year old", "25", "90 (90+ in 1980)", "Missing")),
     yrimmig = factor(c("N/A", "1910 (2000 PUMS: 1910 or earlier)", "2018", "2019")),
     incwage = factor(c("N/A", "top code: $175,000**", "45000", "Missing"))
   )
   ```

2. Open **Data > Data Wrangling > Factor to Numeric**.
3. Select `census_df` as **Data frame**, then select `age`, `yrimmig`, and `incwage`.
4. Keep the defaults (*First numeric match*, *Clean thousand commas & currency symbols*, *Regex mapped to 0*: `Less than 1|less than one year`, *Integer* output).
5. Click **Preview data** (`0, 25, 90, NA` | `NA, 1910, 2018, 2019` | `NA, 175000, 45000, NA`), then click **Submit**.

---

## 🛠️ Dependencies

*   `dplyr` (and `tidyselect`, installed alongside `dplyr`)
*   `stringr` (used for memory-safe regex parsing in *Factor to Numeric*)
*   `rkwarddev` (only required if regenerating plugin XML/JS from `source/`)

#### Troubleshooting (Windows): Missing Binary Dependencies
If package installation on Windows attempts source compilation and fails due to an older bundled R version in RKWard:

1. Download and install the latest version of R from [CRAN](https://cloud.r-project.org/).
2. Open RKWard, go to **Settings**, and run the **"Installation Checker"** (or configure the R backend path).
3. Point RKWard to the newly installed R version to use current pre-compiled CRAN and R-Universe binaries.

---

## ✍️ Author & License

*   **Author:** Alfonso Cano Robles (<alfonso.cano@correo.buap.mx>)
*   **Assisted by:** Gemini, a large language model from Google.
*   **License:** GPL (>= 3)
