// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    function getCol(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\n").filter(function(n){ return n != "" }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\[\[\"(.*?)\"\]\]/);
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
        var first_var = raw_vars_string.split("\n")[0];
        if (first_var.indexOf("[[") > -1) {
            return first_var.substring(0, first_var.indexOf("[["));
        } else if (first_var.indexOf("$") > -1) {
            return first_var.split("$")[0];
        } else {
            return first_var;
        }
    }
  
      var vars = getCol("vars_f2n");
      if (vars.length === 0) return;
      var raw_vars = getValue("vars_f2n");
      var df_name = getDfName(raw_vars, "df_f2n");

      var mode = getValue("mode_f2n");
      var use_delim = getValue("use_delim_f2n") == "1";
      var delim_stop = getValue("delim_stop_f2n").replace(/'/g, "\\'");
      var delim_join = getValue("delim_join_f2n").replace(/'/g, "\\'");
      var clean_sep = getValue("clean_sep_f2n") == "1";
      var allow_neg = getValue("allow_neg_f2n") == "1";
      var zero_pat = getValue("zero_pat_f2n").trim().replace(/'/g, "\\'");
      var na_pat = getValue("na_pat_f2n").trim().replace(/'/g, "\\'");
      var out_type = getValue("out_type_f2n");
      var suffix = getValue("suffix_f2n").trim().replace(/'/g, "\\'");

      if (mode === "all") out_type = "character";

      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; }).join(", ");

      echo("parse_vec_levels <- function(lv) {\n");
      echo("  lv_work <- lv\n");
      if (use_delim && delim_stop !== "") {
        echo("  lv_work <- vapply(stringr::str_split(lv_work, stringr::fixed('" + delim_stop + "'), n = 2L), `[`, character(1L), 1L)\n");
      }
      if (clean_sep) {
        echo("  lv_work <- stringr::str_remove_all(lv_work, '(?<=[0-9]),(?=[0-9])|[$]')\n");
      }
      var num_rx = allow_neg ? "-?[0-9]+([.][0-9]+)?" : "[0-9]+([.][0-9]+)?";
      if (mode === "first") {
        echo("  res <- stringr::str_extract(lv_work, '" + num_rx + "')\n");
      } else if (mode === "last") {
        echo("  m_list <- stringr::str_extract_all(lv_work, '" + num_rx + "')\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else m[length(m)], character(1L))\n");
      } else {
        echo("  m_list <- stringr::str_extract_all(lv_work, '" + num_rx + "')\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else paste(m, collapse = '" + delim_join + "'), character(1L))\n");
      }
      if (zero_pat !== "") {
        echo("  z_idx <- stringr::str_detect(lv, stringr::regex('" + zero_pat + "', ignore_case = TRUE))\n");
        echo("  res[z_idx] <- '0'\n");
      }
      if (na_pat !== "") {
        echo("  na_idx <- stringr::str_detect(lv, stringr::regex('" + na_pat + "', ignore_case = TRUE))\n");
        echo("  res[na_idx] <- NA_character_\n");
      }
      if (out_type === "integer") {
        echo("  suppressWarnings(as.integer(as.numeric(res)))\n");
      } else if (out_type === "numeric") {
        echo("  suppressWarnings(as.numeric(res))\n");
      } else {
        echo("  as.character(res)\n");
      }
      echo("}\n\n");

      echo("parse_col_safe <- function(x) {\n");
      echo("  if (is.factor(x)) {\n");
      echo("    mapa <- parse_vec_levels(levels(x))\n");
      echo("    mapa[as.integer(x)]\n");
      echo("  } else if (is.character(x)) {\n");
      echo("    u_vals <- unique(x)\n");
      echo("    mapa <- parse_vec_levels(u_vals)\n");
      echo("    mapa[match(x, u_vals)]\n");
      echo("  } else {\n");
      if (out_type === "integer") echo("    as.integer(x)\n");
      else if (out_type === "numeric") echo("    as.numeric(x)\n");
      else echo("    as.character(x)\n");
      echo("  }\n");
      echo("}\n\n");

      
      echo("prev_in <- utils::head(" + df_name + "[, c(" + quoted_vars + "), drop = FALSE], 50)\n");
      echo("prev_list <- list()\n");
      echo("for (v in c(" + quoted_vars + ")) {\n");
      if (suffix === "") {
        echo("  prev_list[[paste0(v, '_old')]] <- prev_in[[v]]\n");
        echo("  prev_list[[v]] <- parse_col_safe(prev_in[[v]])\n");
      } else {
        echo("  prev_list[[v]] <- prev_in[[v]]\n");
        echo("  prev_list[[paste0(v, '" + suffix + "')]] <- parse_col_safe(prev_in[[v]])\n");
      }
      echo("}\n");
      echo("preview_data <- as.data.frame(prev_list, stringsAsFactors = FALSE)\n");
      
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(stringr)){stop(" + i18n("Preview not available, because package stringr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(stringr)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    function getCol(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\n").filter(function(n){ return n != "" }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\[\[\"(.*?)\"\]\]/);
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
        var first_var = raw_vars_string.split("\n")[0];
        if (first_var.indexOf("[[") > -1) {
            return first_var.substring(0, first_var.indexOf("[["));
        } else if (first_var.indexOf("$") > -1) {
            return first_var.split("$")[0];
        } else {
            return first_var;
        }
    }
  
      var vars = getCol("vars_f2n");
      if (vars.length === 0) return;
      var raw_vars = getValue("vars_f2n");
      var df_name = getDfName(raw_vars, "df_f2n");

      var mode = getValue("mode_f2n");
      var use_delim = getValue("use_delim_f2n") == "1";
      var delim_stop = getValue("delim_stop_f2n").replace(/'/g, "\\'");
      var delim_join = getValue("delim_join_f2n").replace(/'/g, "\\'");
      var clean_sep = getValue("clean_sep_f2n") == "1";
      var allow_neg = getValue("allow_neg_f2n") == "1";
      var zero_pat = getValue("zero_pat_f2n").trim().replace(/'/g, "\\'");
      var na_pat = getValue("na_pat_f2n").trim().replace(/'/g, "\\'");
      var out_type = getValue("out_type_f2n");
      var suffix = getValue("suffix_f2n").trim().replace(/'/g, "\\'");

      if (mode === "all") out_type = "character";

      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; }).join(", ");

      echo("parse_vec_levels <- function(lv) {\n");
      echo("  lv_work <- lv\n");
      if (use_delim && delim_stop !== "") {
        echo("  lv_work <- vapply(stringr::str_split(lv_work, stringr::fixed('" + delim_stop + "'), n = 2L), `[`, character(1L), 1L)\n");
      }
      if (clean_sep) {
        echo("  lv_work <- stringr::str_remove_all(lv_work, '(?<=[0-9]),(?=[0-9])|[$]')\n");
      }
      var num_rx = allow_neg ? "-?[0-9]+([.][0-9]+)?" : "[0-9]+([.][0-9]+)?";
      if (mode === "first") {
        echo("  res <- stringr::str_extract(lv_work, '" + num_rx + "')\n");
      } else if (mode === "last") {
        echo("  m_list <- stringr::str_extract_all(lv_work, '" + num_rx + "')\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else m[length(m)], character(1L))\n");
      } else {
        echo("  m_list <- stringr::str_extract_all(lv_work, '" + num_rx + "')\n");
        echo("  res <- vapply(m_list, function(m) if (length(m) == 0L) NA_character_ else paste(m, collapse = '" + delim_join + "'), character(1L))\n");
      }
      if (zero_pat !== "") {
        echo("  z_idx <- stringr::str_detect(lv, stringr::regex('" + zero_pat + "', ignore_case = TRUE))\n");
        echo("  res[z_idx] <- '0'\n");
      }
      if (na_pat !== "") {
        echo("  na_idx <- stringr::str_detect(lv, stringr::regex('" + na_pat + "', ignore_case = TRUE))\n");
        echo("  res[na_idx] <- NA_character_\n");
      }
      if (out_type === "integer") {
        echo("  suppressWarnings(as.integer(as.numeric(res)))\n");
      } else if (out_type === "numeric") {
        echo("  suppressWarnings(as.numeric(res))\n");
      } else {
        echo("  as.character(res)\n");
      }
      echo("}\n\n");

      echo("parse_col_safe <- function(x) {\n");
      echo("  if (is.factor(x)) {\n");
      echo("    mapa <- parse_vec_levels(levels(x))\n");
      echo("    mapa[as.integer(x)]\n");
      echo("  } else if (is.character(x)) {\n");
      echo("    u_vals <- unique(x)\n");
      echo("    mapa <- parse_vec_levels(u_vals)\n");
      echo("    mapa[match(x, u_vals)]\n");
      echo("  } else {\n");
      if (out_type === "integer") echo("    as.integer(x)\n");
      else if (out_type === "numeric") echo("    as.numeric(x)\n");
      else echo("    as.character(x)\n");
      echo("  }\n");
      echo("}\n\n");

      
      echo("data_num <- " + df_name + "\n");
      echo("for (v in c(" + quoted_vars + ")) {\n");
      echo("  new_v <- paste0(v, '" + suffix + "')\n");
      echo("  old_lbl <- attr(data_num[[v]], 'label')\n");
      echo("  old_meta <- attr(data_num[[v]], '.rk.meta')\n");
      echo("  data_num[[new_v]] <- parse_col_safe(data_num[[v]])\n");
      echo("  if (!is.null(old_lbl)) attr(data_num[[new_v]], 'label') <- old_lbl\n");
      echo("  if (!is.null(old_meta)) attr(data_num[[new_v]], '.rk.meta') <- old_meta\n");
      echo("}\n");
      
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Factor to Numeric results")).print();	
	}
    if(getValue("save_f2n.active")) {
      var save_name = getValue("save_f2n").replace(/"/g, "\\\"");
      echo("rk.header(\"Factor to Numeric Created in: " + save_name + "\", level=3, toc=FALSE)\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var saveF2n = getValue("save_f2n");
		var saveF2nActive = getValue("save_f2n.active");
		var saveF2nParent = getValue("save_f2n.parent");
		// assign object to chosen environment
		if(saveF2nActive) {
			echo(".GlobalEnv$" + saveF2n + " <- data_num\n");
		}	
	}

}

