local({
  # =========================================================================================
  # 1. Package Definition and Metadata
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.08-1")

  plugin_name <- "rk.data.wrangling"
  plugin_ver <- "0.2.0"

  package_about <- rk.XML.about(
    name = plugin_name,
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "A suite of plugins for modern data manipulation using 'dplyr' and 'stringr'. Includes batch transformations, recoding, composite scores, and memory-safe factor-to-numeric parsing.",
      version = plugin_ver,
      date = format(Sys.Date(), "%Y-%m-%d"),
      url = "https://github.com/AlfCano/rk.data.wrangling",
      license = "GPL (>= 3)"
    )
  )

  dependencies_node <- rk.XML.dependencies(
    dependencies = list(R.min = "3.5.0"),
    package = list(c(name = "dplyr"), c(name = "stringr"))
  )

  # =========================================================================================
  # 2. JS Helpers
  # =========================================================================================
  js_common_helper <- '
    function getCol(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\\n").filter(function(n){ return n != "" }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\\[\\[\\"(.*?)\\"\\]\\]/);
                return m ? m[1] : item;
            } else if (item.indexOf("$") > -1) {
                return item.substring(item.lastIndexOf("$") + 1);
            }
            return item;
        });
    }

    function getDfName(raw_vars_string, df_slot_id) {
        if (df_slot_id) {
            var df_val = getValue(df_slot_id);
            if (df_val && df_val !== "") return df_val;
        }
        if (!raw_vars_string) return "";
        var first_var = raw_vars_string.split("\\n")[0];
        if (first_var.indexOf("[[") > -1) {
            return first_var.substring(0, first_var.indexOf("[["));
        } else if (first_var.indexOf("$") > -1) {
            return first_var.split("$")[0];
        } else {
            return first_var;
        }
    }
  '

  # =========================================================================================
  # 3. Component A: Batch Transform
  # =========================================================================================
  tr_selector <- rk.XML.varselector(id.name = "sel_tr")
  tr_df <- rk.XML.varslot(label = "Data frame", source = "sel_tr", classes = "data.frame", required = TRUE, id.name = "df_tr")
  tr_vars <- rk.XML.varslot(label = "Variables to transform", source = "sel_tr", multi = TRUE, required = TRUE, id.name = "vars_tr")
  tr_group <- rk.XML.varslot(label = "Grouping variable(s) (Optional)", source = "sel_tr", multi = TRUE, id.name = "vars_group_tr")

  tr_func_drop <- rk.XML.dropdown(label = "Function", id.name = "func_tr", options = list(
      "Logarithm (log)" = list(val = "log", chk = TRUE),
      "Log10 (log10)" = list(val = "log10"),
      "Exponential (exp)" = list(val = "exp"),
      "Square Root (sqrt)" = list(val = "sqrt"),
      "Abs (abs)" = list(val = "abs"),
      "Standardize (scale)" = list(val = "scale"),
      "Mean (mean)" = list(val = "mean"),
      "Median (median)" = list(val = "median"),
      "Sum (sum)" = list(val = "sum"),
      "Standard Deviation (sd)" = list(val = "sd"),
      "Variance (var)" = list(val = "var"),
      "Min (min)" = list(val = "min"),
      "Max (max)" = list(val = "max"),
      "Convert to Numeric" = list(val = "as.numeric"),
      "Convert to Factor" = list(val = "as.factor"),
      "Custom..." = list(val = "custom")
  ))
  tr_narm <- rk.XML.cbox(label = "Ignore NAs (na.rm = TRUE)", value = "1", chk = TRUE, id.name = "tr_narm_cbox")
  tr_cust_input <- rk.XML.input(label = "Custom function (e.g., function(x) x^2)", id.name = "func_cust")

  tr_naming <- rk.XML.input(label = "Naming pattern (glue syntax)", initial = "{.col}_{.fn}", id.name = "names_tr")
  tr_help_label <- rk.XML.text("Use <b>{.col}</b> for original name and <b>{.fn}</b> for function name.<br>Leave empty to overwrite original variables.")
  tr_append <- rk.XML.cbox(label = "Append to original dataset (mutate)", value = "1", chk = TRUE, id.name = "tr_append")

  tr_save <- rk.XML.saveobj(label="Save to (overwrite or new object)", initial="data_tr", chk=TRUE, id.name="save_tr")
  tr_preview <- rk.XML.preview(label="Preview data", id.name="preview_tr", mode="data")
  tr_preview_note <- rk.XML.text("<i>Note: Preview limited to working columns (old & new) and 50 rows.<br><b>Warning:</b> Aggregation functions (sum, mean) in preview will only reflect the 50 sampled rows.</i>")

  tr_dialog <- rk.XML.dialog(label = "Batch Transform Variables", child = rk.XML.tabbook(tabs = list(
      "Variable Selection" = rk.XML.row(
          rk.XML.col(tr_selector),
          rk.XML.col(tr_df, tr_vars, rk.XML.stretch(), rk.XML.frame(tr_group, label = "Grouped Calculation"))
      ),
      "Transformation" = rk.XML.col(tr_func_drop, tr_narm, tr_cust_input, rk.XML.stretch()),
      "Output Options" = rk.XML.col(tr_naming, tr_help_label, tr_append, rk.XML.stretch(), tr_preview, tr_preview_note, tr_save)
  )))

  conv_tr_cust <- rk.XML.convert(sources = list(string = tr_func_drop), mode = c(equals = "custom"), id.name = "conv_tr_cust")
  tr_logic <- rk.XML.logic(
    conv_tr_cust,
    rk.XML.connect(governor = tr_df, get = "available", client = tr_selector, set = "root"),
    rk.XML.connect(governor = conv_tr_cust, client = tr_cust_input, set = "enabled")
  )

  js_gen_tr <- function(is_preview) {
    paste0(js_common_helper, '
      var vars = getCol("vars_tr");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\\`" + v + "\\`"; });
      var quoted_vars = vars.map(function(v) { return "\'" + v.replace(/\'/g, "\\\\\'") + "\'"; });
      var raw_vars = getValue("vars_tr");
      var df_name = getDfName(raw_vars, "df_tr");

      var func = getValue("func_tr");
      var func_cust = getValue("func_cust");
      var use_na_rm = getValue("tr_narm_cbox") == "1";
      var naming = getValue("names_tr");
      var groups = getCol("vars_group_tr");
      var append = getValue("tr_append");
      var dplyr_verb = (append == "1") ? "mutate" : "transmute";

      var group_start = "";
      var group_end = "";
      if (groups.length > 0) {
          var safe_groups = groups.map(function(g) { return "\\`" + g + "\\`"; });
          group_start = " %>% dplyr::group_by(" + safe_groups.join(", ") + ")";
          group_end = " %>% dplyr::ungroup()";
      }

      var fn_call = "";
      if (func == "custom") {
          fn_call = func_cust;
      } else {
          if (use_na_rm && ["mean","median","sum","sd","var","min","max"].indexOf(func) > -1) {
             fn_call = "list(" + func + " = ~ " + func + "(., na.rm = TRUE))";
          } else {
             fn_call = func;
          }
      }
      var name_arg = (naming == "") ? "" : ", .names = \\"" + naming + "\\"";

      ', if(is_preview) '
      var all_cols = groups.concat(vars).filter(function(v, i, a) { return a.indexOf(v) === i; });
      var quoted_all = all_cols.map(function(v) { return "\'" + v.replace(/\'/g, "\\\\\'") + "\'"; });
      echo("prev_df <- utils::head(" + df_name + "[, c(" + quoted_all.join(", ") + "), drop = FALSE], 50)\\n");
      if (naming === "") {
          echo("prev_orig <- prev_df[, c(" + quoted_vars.join(", ") + "), drop = FALSE]\\n");
          echo("names(prev_orig) <- paste0(names(prev_orig), \'_old\')\\n");
          echo("prev_new <- prev_df" + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + "))" + group_end + "\\n");
          echo("preview_data <- as.data.frame(cbind(prev_orig, prev_new))\\n");
      } else {
          echo("preview_data <- as.data.frame(prev_df" + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + name_arg + "))" + group_end + ")\\n");
      }
      ' else '
      echo("data_tr <- " + df_name + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + name_arg + "))" + group_end + "\\n");
      '
    )
  }

  js_print_tr <- 'if(getValue("save_tr.active")) { echo("rk.header(\\"Batch Transform Created: " + getValue("save_tr") + "\\", level=3, toc=FALSE)\\n"); }'

  # =========================================================================================
  # 4. Component B: Batch Recode
  # =========================================================================================
  rc_selector <- rk.XML.varselector(id.name = "sel_rc")
  rc_df <- rk.XML.varslot(label = "Data frame", source = "sel_rc", classes = "data.frame", required = TRUE, id.name = "df_rc")
  rc_vars <- rk.XML.varslot(label = "Variables to recode", source = "sel_rc", multi = TRUE, required = TRUE, id.name = "vars_rc")

  rc_matrix <- rk.XML.matrix(label = "Mapping Rules", id.name = "matrix_rules", columns = 2, min = 0, horiz_headers = c("Old Value", "New Value"), mode = "string")
  rc_in_type <- rk.XML.dropdown(label = "Input Data Type (Old Value)", id.name = "type_rc_in", options = list("Numeric / Integer" = list(val = "numeric", chk = TRUE), "Character / Factor" = list(val = "character")))
  rc_else_radio <- rk.XML.radio(label = "Unmatched values (Else)", id.name = "rad_else_mode", options = list("Copy original values (Default)" = list(val = "copy", chk = TRUE), "Set to NA" = list(val = "na"), "Specific value..." = list(val = "specific")))
  rc_else_custom <- rk.XML.input(label = "Value", id.name = "inp_else_custom", initial = "Other")

  rc_out_type <- rk.XML.dropdown(label = "Output Data Type (New Value)", id.name = "type_rc_out", options = list("Numeric / Integer" = list(val = "numeric"), "Character / Factor" = list(val = "character", chk = TRUE)))
  rc_suffix <- rk.XML.input(label = "Suffix", id.name = "suffix_rc", initial = "_rec")
  rc_as_factor <- rk.XML.cbox(label = "Convert output to factor", id.name = "as_factor_rc", value = "1", chk=TRUE)

  rc_save <- rk.XML.saveobj(label="Save result object", initial="data_rec", chk=TRUE, id.name="save_rc")
  rc_preview <- rk.XML.preview(label="Preview data", id.name="preview_rc", mode="data")
  rc_preview_note <- rk.XML.text("<i>Note: Preview limited to working columns (old & new) and 50 rows.</i>")
  rc_note_na <- rk.XML.text("<b>Important note:</b> To set values as missing, type <b>NA</b> (uppercase, no quotes) in the <i>New Value</i> column.")

  rc_dialog <- rk.XML.dialog(label = "Batch Recode Variables", child = rk.XML.tabbook(tabs = list(
      "Variable Selection" = rk.XML.row(rk.XML.col(rc_selector), rk.XML.col(rc_df, rc_vars, rk.XML.stretch())),
      "Recode Rules" = rk.XML.col(rc_in_type, rc_matrix, rc_note_na, rk.XML.frame(rc_else_radio, rc_else_custom, label="Default Behavior")),
      "Output Options" = rk.XML.col(rc_out_type, rc_suffix, rc_as_factor, rk.XML.stretch(), rc_preview, rc_preview_note, rc_save)
  )))

  conv_rc_spec <- rk.XML.convert(sources = list(string = rc_else_radio), mode = c(equals = "specific"), id.name = "conv_rc_spec")
  rc_logic <- rk.XML.logic(
    conv_rc_spec,
    rk.XML.connect(governor = rc_df, get = "available", client = rc_selector, set = "root"),
    rk.XML.connect(governor = conv_rc_spec, client = rc_else_custom, set = "enabled")
  )

  js_gen_rc <- function(is_preview) {
    paste0(js_common_helper, '
      var vars = getCol("vars_rc");
      if (vars.length === 0) return;

      var safe_vars = vars.map(function(v) { return "\\`" + v + "\\`"; });
      var quoted_vars = vars.map(function(v) { return "\'" + v.replace(/\'/g, "\\\\\'") + "\'"; });
      var raw_vars = getValue("vars_rc");
      var df_name = getDfName(raw_vars, "df_rc");

      var in_type = getValue("type_rc_in");
      var out_type = getValue("type_rc_out");
      var suffix = getValue("suffix_rc");
      var as_fac = getValue("as_factor_rc");
      var else_mode = getValue("rad_else_mode");
      var else_custom = getValue("inp_else_custom");

      var olds = getList("matrix_rules.0");
      var news = getList("matrix_rules.1");
      var args = [];

      for (var i = 0; i < olds.length; i++) {
          var lhs = String(olds[i]).trim();
          var rhs = String(news[i]).trim();
          if (lhs === "" || rhs === "") continue;

          if (in_type == "character") {
             var is_na_lhs = (lhs === "NA" || lhs === "NA_character_");
             if (!is_na_lhs && !lhs.startsWith("\\"") && !lhs.startsWith("\\\'")) lhs = "\\"" + lhs + "\\"";
          }

          if (in_type == "character" || out_type == "character") {
             if (rhs === "NA") rhs = "NA_character_";
             var is_na_rhs = (rhs === "NA_character_" || rhs === "NA_real_" || rhs === "NA_integer_");
             if (!is_na_rhs && !rhs.startsWith("\\"") && !rhs.startsWith("\\\'")) {
                 rhs = "\\"" + rhs + "\\"";
             }
          } else {
             if (rhs === "NA") rhs = "NA_real_";
          }
          args.push(lhs + " ~ " + rhs);
      }

      if (else_mode == "copy") {
          if (in_type == "character") args.push(".default = as.character(.)");
          else args.push(".default = .");
      } else if (else_mode == "na") {
          args.push(".default = " + ((in_type == "character" || out_type == "character") ? "NA_character_" : "NA_real_"));
      } else if (else_mode == "specific") {
          var def_val = else_custom;
          if ((in_type == "character" || out_type == "character") && def_val != "NA" && def_val != "NA_character_" && !def_val.startsWith("\\"")) {
              def_val = "\\"" + def_val + "\\"";
          }
          args.push(".default = " + def_val);
      }

      var match_args = args.join(", ");
      var name_arg = (suffix == "") ? "" : ", .names = \\"{.col}" + suffix + "\\"";
      var input_wrapper = (in_type == "character") ? "as.character(.)" : ".";
      var func_call = "dplyr::case_match(" + input_wrapper + ", " + match_args + ")";

      if (out_type == "numeric") {
          func_call = "suppressWarnings(as.numeric(" + func_call + "))";
      } else if (as_fac == "1") {
          func_call = "as.factor(" + func_call + ")";
      }

      var final_formula = "~ { .res <- " + func_call + "; attr(.res, \\\"label\\\") <- attr(., \\\"label\\\"); attr(.res, \\\".rk.meta\\\") <- attr(., \\\".rk.meta\\\"); .res }";

      ', if(is_preview) '
      echo("prev_df <- utils::head(" + df_name + "[, c(" + quoted_vars.join(", ") + "), drop = FALSE], 50)\\n");
      if (suffix === "") {
          echo("prev_orig <- prev_df\\n");
          echo("names(prev_orig) <- paste0(names(prev_orig), \'_old\')\\n");
          echo("prev_new <- prev_df %>% dplyr::mutate(dplyr::across(c(" + safe_vars.join(", ") + "), " + final_formula + "))\\n");
          echo("preview_data <- as.data.frame(cbind(prev_orig, prev_new))\\n");
      } else {
          echo("preview_data <- as.data.frame(prev_df %>% dplyr::mutate(dplyr::across(c(" + safe_vars.join(", ") + "), " + final_formula + name_arg + ")))\\n");
      }
      ' else '
      echo("data_rec <- " + df_name + " %>% dplyr::mutate(dplyr::across(c(" + safe_vars.join(", ") + "), " + final_formula + name_arg + "))\\n");
      '
    )
  }

  js_print_rc <- '
    if(getValue("save_rc.active")) {
      var save_name = getValue("save_rc").replace(/"/g, "\\\\\\"");
      echo("rk.header(\\"Recoded Variables Created in: " + save_name + "\\", level=3, toc=FALSE)\\n");
    }
  '

  # =========================================================================================
  # 5. Component C: Composite Score
  # =========================================================================================
  cp_selector <- rk.XML.varselector(id.name = "sel_cp")
  cp_df <- rk.XML.varslot(label = "Data frame", source = "sel_cp", classes = "data.frame", required = TRUE, id.name = "df_cp")
  cp_vars <- rk.XML.varslot(label = "Items to aggregate", source = "sel_cp", multi = TRUE, required = TRUE, id.name = "vars_cp")

  cp_method <- rk.XML.dropdown(label = "Aggregation Method", id.name = "method_cp", options = list(
    "Mean (Average)" = list(val = "rowMeans", chk = TRUE),
    "Sum (Total)" = list(val = "rowSums"),
    "Median" = list(val = "median"),
    "Minimum" = list(val = "pmin"),
    "Maximum" = list(val = "pmax"),
    "Range (Max - Min)" = list(val = "range"),
    "Interquartile Range (IQR)" = list(val = "iqr"),
    "Standard Deviation (SD)" = list(val = "sd"),
    "Variance" = list(val = "var"),
    "Coefficient of Variation (SD / Mean)" = list(val = "cv"),
    "Geometric Mean" = list(val = "gmean"),
    "Product" = list(val = "prod"),
    "Count (N valid)" = list(val = "count"),
    "Count Missing (N NAs)" = list(val = "count_na"),
    "Proportion Valid (0 to 1)" = list(val = "prop_valid"),
    "First Non-Missing (coalesce)" = list(val = "coalesce"),
    "Custom row function..." = list(val = "custom")
  ))
  cp_na <- rk.XML.cbox(label = "Remove NAs (na.rm = TRUE)", value = "1", chk = TRUE, id.name = "na_cp")

  cp_cust_input <- rk.XML.input(
    label = "Custom function (x = row vector)",
    initial = "function(x) mean(x, trim = 0.1, na.rm = TRUE)",
    id.name = "cust_cp"
  )
  cp_cust_note <- rk.XML.text("<i>Examples: <code>function(x) sum(x &gt;= 4, na.rm = TRUE)</code> or <code>function(x) weighted.mean(x, c(0.6, 0.4), na.rm = TRUE)</code></i>")
  cp_cust_frame <- rk.XML.frame(cp_cust_input, cp_cust_note, label = "Custom Row Function", id.name = "frm_cp_cust")

  cp_is_custom <- rk.XML.convert(sources = list(string = cp_method), mode = c(equals = "custom"), id.name = "cp_is_custom")
  cp_logic <- rk.XML.logic(
    cp_is_custom,
    rk.XML.connect(governor = cp_df, get = "available", client = cp_selector, set = "root"),
    rk.XML.connect(governor = cp_is_custom, client = cp_cust_frame, set = "visible")
  )

  cp_newname <- rk.XML.input(label = "Name of new variable", initial = "new_score", required = TRUE, id.name = "name_cp")
  cp_append <- rk.XML.cbox(label = "Append to original dataset", value = "1", chk = TRUE, id.name = "append_cp")

  cp_save <- rk.XML.saveobj(label="Save result as", initial="data_score", chk=TRUE, id.name="save_cp")
  cp_preview <- rk.XML.preview(label="Preview data", id.name="preview_cp", mode="data")
  cp_preview_note <- rk.XML.text("<i>Note: Preview limited to working columns (items & score) and 50 rows.</i>")

  cp_dialog <- rk.XML.dialog(label = "Create Composite Score", child = rk.XML.tabbook(tabs = list(
      "Variable Selection" = rk.XML.row(rk.XML.col(cp_selector), rk.XML.col(cp_df, cp_vars, rk.XML.stretch())),
      "Settings" = rk.XML.col(cp_method, cp_na, cp_cust_frame, rk.XML.stretch()),
      "Output Options" = rk.XML.col(cp_newname, cp_append, rk.XML.stretch(), cp_preview, cp_preview_note, cp_save)
  )))

  js_gen_cp <- function(is_preview) {
    paste0(js_common_helper, '
      var vars = getCol("vars_cp");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\\`" + v + "\\`"; });
      var quoted_vars = vars.map(function(v) { return "\'" + v.replace(/\'/g, "\\\\\'") + "\'"; });
      var raw_vars = getValue("vars_cp");
      var df_name = getDfName(raw_vars, "df_cp");

      var method = getValue("method_cp");
      var newname = getValue("name_cp").trim();
      var safe_newname = "\\`" + newname + "\\`";
      var use_na = getValue("na_cp") == "1";
      var na_arg = use_na ? "TRUE" : "FALSE";
      var append = getValue("append_cp");
      var cust_fn = getValue("cust_cp");
      var vars_str = "dplyr::pick(c(" + safe_vars.join(", ") + "))";
      var calc_code = "";

      if (method == "rowMeans") { calc_code = "rowMeans(" + vars_str + ", na.rm = " + na_arg + ")"; }
      else if (method == "rowSums") { calc_code = "rowSums(" + vars_str + ", na.rm = " + na_arg + ")"; }
      else if (method == "pmin") { calc_code = "do.call(pmin, c(" + vars_str + ", list(na.rm = " + na_arg + ")))"; }
      else if (method == "pmax") { calc_code = "do.call(pmax, c(" + vars_str + ", list(na.rm = " + na_arg + ")))"; }
      else if (method == "range") {
        calc_code = "apply(" + vars_str + ", 1, function(x) if (all(is.na(x)) || (!" + na_arg + " && any(is.na(x)))) NA_real_ else max(x, na.rm = TRUE) - min(x, na.rm = TRUE))";
      }
      else if (method == "iqr") { calc_code = "apply(" + vars_str + ", 1, IQR, na.rm = " + na_arg + ")"; }
      else if (method == "sd") { calc_code = "apply(" + vars_str + ", 1, sd, na.rm = " + na_arg + ")"; }
      else if (method == "median") { calc_code = "apply(" + vars_str + ", 1, median, na.rm = " + na_arg + ")"; }
      else if (method == "var") { calc_code = "apply(" + vars_str + ", 1, var, na.rm = " + na_arg + ")"; }
      else if (method == "cv") {
        calc_code = "apply(" + vars_str + ", 1, function(x) { m <- mean(x, na.rm = " + na_arg + "); if (is.na(m) || m == 0) NA_real_ else sd(x, na.rm = " + na_arg + ") / m })";
      }
      else if (method == "gmean") {
        calc_code = "apply(" + vars_str + ", 1, function(x) if (any(x <= 0, na.rm = TRUE)) NA_real_ else exp(mean(log(x), na.rm = " + na_arg + ")))";
      }
      else if (method == "prod") { calc_code = "apply(" + vars_str + ", 1, prod, na.rm = " + na_arg + ")"; }
      else if (method == "count") { calc_code = "rowSums(!is.na(" + vars_str + "))"; }
      else if (method == "count_na") { calc_code = "rowSums(is.na(" + vars_str + "))"; }
      else if (method == "prop_valid") { calc_code = "rowMeans(!is.na(" + vars_str + "))"; }
      else if (method == "coalesce") { calc_code = "do.call(dplyr::coalesce, as.list(" + vars_str + "))"; }
      else if (method == "custom") {
        if (!cust_fn) return;
        calc_code = "apply(" + vars_str + ", 1, " + cust_fn + ")";
      }

      ', if(is_preview) '
      echo("prev_df <- utils::head(" + df_name + "[, c(" + quoted_vars.join(", ") + "), drop = FALSE], 50)\\n");
      echo("preview_data <- as.data.frame(prev_df %>% dplyr::mutate(" + safe_newname + " = " + calc_code + "))\\n");
      ' else '
      if (append == "1") {
          echo("data_score <- " + df_name + " %>% dplyr::mutate(" + safe_newname + " = " + calc_code + ")\\n");
      } else {
          echo("data_score <- " + df_name + " %>% dplyr::transmute(" + safe_newname + " = " + calc_code + ")\\n");
      }
      '
    )
  }

  js_print_cp <- '
    if(getValue("save_cp.active")) {
      var save_name = getValue("save_cp").replace(/"/g, "\\\\\\"");
      echo("rk.header(\\"Composite Score Created: " + save_name + "\\", level=3, toc=FALSE)\\n");
    }
  '

  # =========================================================================================
  # 6. Component D (NEW): Factor to Numeric (Memory-Safe via levels() + stringr)
  # =========================================================================================
  f2n_selector <- rk.XML.varselector(id.name = "sel_f2n")
  f2n_df   <- rk.XML.varslot(label = "Data frame", source = "sel_f2n", classes = "data.frame", required = TRUE, id.name = "df_f2n")
  f2n_vars <- rk.XML.varslot(label = "Factor / Character variables to parse", source = "sel_f2n", multi = TRUE, required = TRUE, id.name = "vars_f2n")

  f2n_mode <- rk.XML.dropdown(label = "Numeric Extraction Match", id.name = "mode_f2n", options = list(
    "First numeric match (e.g. '1910 (2000 PUMS)' -> 1910)" = list(val = "first", chk = TRUE),
    "Last numeric match (e.g. '1915-1924' -> 1924)"         = list(val = "last"),
    "Extract ALL numbers & join into text column"           = list(val = "all")
  ))
  f2n_use_delim  <- rk.XML.cbox(label = "Limit extraction until a stop delimiter", value = "1", chk = FALSE, id.name = "use_delim_f2n")
  f2n_delim_stop <- rk.XML.input(label = "Stop delimiter (e.g. '(' or type a space)", initial = "(", id.name = "delim_stop_f2n")
  f2n_delim_join <- rk.XML.input(label = "Join separator (for 'Extract ALL' mode)", initial = ",", id.name = "delim_join_f2n")

  f2n_clean_sep <- rk.XML.cbox(label = "Clean thousand commas & currency symbols (e.g. $175,000 -> 175000)", value = "1", chk = TRUE, id.name = "clean_sep_f2n")
  f2n_allow_neg <- rk.XML.cbox(label = "Allow negative signs (-)", value = "1", chk = TRUE, id.name = "allow_neg_f2n")
  f2n_zero_pat  <- rk.XML.input(label = "Regex pattern mapped to 0 (optional, leave empty to disable)", initial = "Less than 1|less than one year", id.name = "zero_pat_f2n")
  f2n_na_pat    <- rk.XML.input(label = "Regex pattern mapped to NA (optional, e.g. Missing|Refused|999)", id.name = "na_pat_f2n")

  f2n_out_type <- rk.XML.dropdown(label = "Output data type", id.name = "out_type_f2n", options = list(
    "Integer (as.integer - Half RAM)" = list(val = "integer", chk = TRUE),
    "Numeric / Double (as.numeric)"   = list(val = "numeric"),
    "Character (required for 'Extract ALL' joined output)" = list(val = "character")
  ))
  f2n_suffix       <- rk.XML.input(label = "Suffix (leave empty to overwrite original)", initial = "_num", id.name = "suffix_f2n")
  f2n_save         <- rk.XML.saveobj(label = "Save result object", initial = "data_num", chk = TRUE, id.name = "save_f2n")
  f2n_preview      <- rk.XML.preview(label = "Preview data", id.name = "preview_f2n", mode = "data")
  f2n_preview_note <- rk.XML.text("<i>Note: Preview limited to working columns (old & new) and 50 rows. Operates only on factor levels() to protect RAM.</i>")

  f2n_dialog <- rk.XML.dialog(label = "Factor to Numeric", child = rk.XML.tabbook(tabs = list(
    "Variable Selection" = rk.XML.row(
      rk.XML.col(f2n_selector),
      rk.XML.col(f2n_df, f2n_vars, rk.XML.stretch())
    ),
    "Parsing Rules" = rk.XML.col(
      f2n_mode,
      rk.XML.row(f2n_use_delim, f2n_delim_stop),
      f2n_delim_join,
      f2n_clean_sep,
      f2n_allow_neg,
      f2n_zero_pat,
      f2n_na_pat,
      rk.XML.stretch()
    ),
    "Output Options" = rk.XML.col(
      f2n_out_type, f2n_suffix, rk.XML.stretch(), f2n_preview, f2n_preview_note, f2n_save
    )
  )))

  conv_f2n_all <- rk.XML.convert(sources = list(string = f2n_mode), mode = c(equals = "all"), id.name = "conv_f2n_all")
  f2n_logic <- rk.XML.logic(
    conv_f2n_all,
    rk.XML.connect(governor = f2n_df, get = "available", client = f2n_selector, set = "root"),
    rk.XML.connect(governor = f2n_use_delim, get = "state", client = f2n_delim_stop, set = "enabled"),
    rk.XML.connect(governor = conv_f2n_all, client = f2n_delim_join, set = "enabled")
  )

  js_gen_f2n <- function(is_preview) {
    paste0(js_common_helper, '
      var vars = getCol("vars_f2n");
      if (vars.length === 0) return;
      var raw_vars = getValue("vars_f2n");
      var df_name = getDfName(raw_vars, "df_f2n");

      var mode = getValue("mode_f2n");
      var use_delim = getValue("use_delim_f2n") == "1";
      var delim_stop = getValue("delim_stop_f2n").replace(/\'/g, "\\\\\'");
      var delim_join = getValue("delim_join_f2n").replace(/\'/g, "\\\\\'");
      var clean_sep = getValue("clean_sep_f2n") == "1";
      var allow_neg = getValue("allow_neg_f2n") == "1";
      var zero_pat = getValue("zero_pat_f2n").trim().replace(/\'/g, "\\\\\'");
      var na_pat = getValue("na_pat_f2n").trim().replace(/\'/g, "\\\\\'");
      var out_type = getValue("out_type_f2n");
      var suffix = getValue("suffix_f2n").trim().replace(/\'/g, "\\\\\'");

      if (mode === "all") out_type = "character";

      var quoted_vars = vars.map(function(v) { return "\'" + v.replace(/\'/g, "\\\\\'") + "\'"; }).join(", ");

      echo("parse_vec_levels <- function(lv) {\\n");
      echo("  lv_work <- lv\\n");
      if (use_delim && delim_stop !== "") {
        echo("  lv_work <- vapply(stringr::str_split(lv_work, stringr::fixed(\'" + delim_stop + "\'), n = 2L), `[`, character(1L), 1L)\\n");
      }
      if (clean_sep) {
        echo("  lv_work <- stringr::str_remove_all(lv_work, \'(?<=[0-9]),(?=[0-9])|[$]\')\\n");
      }
      var num_rx = allow_neg ? "-?[0-9]+([.][0-9]+)?" : "[0-9]+([.][0-9]+)?";
      if (mode === "first") {
        echo("  res <- stringr::str_extract(lv_work, \'" + num_rx + "\')\\n");
      } else if (mode === "last") {
        echo("  m_list <- stringr::str_extract_all(lv_work, \'" + num_rx + "\')\\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else m[length(m)], character(1L))\\n");
      } else {
        echo("  m_list <- stringr::str_extract_all(lv_work, \'" + num_rx + "\')\\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else paste(m, collapse = \'" + delim_join + "\'), character(1L))\\n");
      }
      if (zero_pat !== "") {
        echo("  z_idx <- stringr::str_detect(lv, stringr::regex(\'" + zero_pat + "\', ignore_case = TRUE))\\n");
        echo("  res[z_idx] <- \'0\'\\n");
      }
      if (na_pat !== "") {
        echo("  na_idx <- stringr::str_detect(lv, stringr::regex(\'" + na_pat + "\', ignore_case = TRUE))\\n");
        echo("  res[na_idx] <- NA_character_\\n");
      }
      if (out_type === "integer") {
        echo("  suppressWarnings(as.integer(as.numeric(res)))\\n");
      } else if (out_type === "numeric") {
        echo("  suppressWarnings(as.numeric(res))\\n");
      } else {
        echo("  as.character(res)\\n");
      }
      echo("}\\n\\n");

      echo("parse_col_safe <- function(x) {\\n");
      echo("  if (is.factor(x)) {\\n");
      echo("    mapa <- parse_vec_levels(levels(x))\\n");
      echo("    mapa[as.integer(x)]\\n");
      echo("  } else if (is.character(x)) {\\n");
      echo("    u_vals <- unique(x)\\n");
      echo("    mapa <- parse_vec_levels(u_vals)\\n");
      echo("    mapa[match(x, u_vals)]\\n");
      echo("  } else {\\n");
      if (out_type === "integer") echo("    as.integer(x)\\n");
      else if (out_type === "numeric") echo("    as.numeric(x)\\n");
      else echo("    as.character(x)\\n");
      echo("  }\\n");
      echo("}\\n\\n");

      ', if(is_preview) '
      echo("prev_in <- utils::head(" + df_name + "[, c(" + quoted_vars + "), drop = FALSE], 50)\\n");
      echo("prev_list <- list()\\n");
      echo("for (v in c(" + quoted_vars + ")) {\\n");
      if (suffix === "") {
        echo("  prev_list[[paste0(v, \'_old\')]] <- prev_in[[v]]\\n");
        echo("  prev_list[[v]] <- parse_col_safe(prev_in[[v]])\\n");
      } else {
        echo("  prev_list[[v]] <- prev_in[[v]]\\n");
        echo("  prev_list[[paste0(v, \'" + suffix + "\')]] <- parse_col_safe(prev_in[[v]])\\n");
      }
      echo("}\\n");
      echo("preview_data <- as.data.frame(prev_list, stringsAsFactors = FALSE)\\n");
      ' else '
      echo("data_num <- " + df_name + "\\n");
      echo("for (v in c(" + quoted_vars + ")) {\\n");
      echo("  new_v <- paste0(v, \'" + suffix + "\')\\n");
      echo("  old_lbl <- attr(data_num[[v]], \'label\')\\n");
      echo("  old_meta <- attr(data_num[[v]], \'.rk.meta\')\\n");
      echo("  data_num[[new_v]] <- parse_col_safe(data_num[[v]])\\n");
      echo("  if (!is.null(old_lbl)) attr(data_num[[new_v]], \'label\') <- old_lbl\\n");
      echo("  if (!is.null(old_meta)) attr(data_num[[new_v]], \'.rk.meta\') <- old_meta\\n");
      echo("}\\n");
      '
    )
  }

  js_print_f2n <- '
    if(getValue("save_f2n.active")) {
      var save_name = getValue("save_f2n").replace(/"/g, "\\\\\\"");
      echo("rk.header(\\"Factor to Numeric Created in: " + save_name + "\\", level=3, toc=FALSE)\\n");
    }
  '

  # =========================================================================================
  # 7. Final Skeleton Generation
  # =========================================================================================
  comp_recode <- rk.plugin.component(
    "Batch Recode",
    xml = list(dialog = rc_dialog, logic = rc_logic),
    js = list(require = c("dplyr"), calculate = js_gen_rc(FALSE), preview = js_gen_rc(TRUE), printout = js_print_rc),
    hierarchy = list("data", "Data Wrangling"),
    rkh = list(summary = rk.rkh.summary("Recode multiple variables using a grid of Old/New values."))
  )

  comp_composite <- rk.plugin.component(
    "Create Composite Score",
    xml = list(dialog = cp_dialog, logic = cp_logic),
    js = list(require = c("dplyr"), calculate = js_gen_cp(FALSE), preview = js_gen_cp(TRUE), printout = js_print_cp),
    hierarchy = list("data", "Data Wrangling"),
    rkh = list(summary = rk.rkh.summary("Calculate row-wise scores (Mean/Sum/Custom) from multiple variables."))
  )

  comp_f2n <- rk.plugin.component(
    "Factor to Numeric",
    xml = list(dialog = f2n_dialog, logic = f2n_logic),
    js = list(require = c("stringr"), calculate = js_gen_f2n(FALSE), preview = js_gen_f2n(TRUE), printout = js_print_f2n),
    hierarchy = list("data", "Data Wrangling"),
    rkh = list(summary = rk.rkh.summary("Extract numeric values from factor levels in bulk using stringr without high RAM overhead."))
  )

  unlink(plugin_name, recursive = TRUE)

  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = tr_dialog, logic = tr_logic),
    js = list(require = c("dplyr"), calculate = js_gen_tr(FALSE), preview = js_gen_tr(TRUE), printout = js_print_tr),
    rkh = list(summary = rk.rkh.summary("Apply a function to multiple variables simultaneously using dplyr::across.")),
    pluginmap = list(name = "Batch Transform", hierarchy = list("data", "Data Wrangling")),
    components = list(comp_recode, comp_composite, comp_f2n),
    dependencies = dependencies_node,
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE, overwrite = TRUE, show = FALSE
  )

  cat(sprintf("\nPlugin '%s' (v%s) generated successfully.\n", plugin_name, plugin_ver))
})
