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
  
      var vars = getCol("vars_cp");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\`" + v + "\`"; });
      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; });
      var raw_vars = getValue("vars_cp");
      var df_name = getDfName(raw_vars, "df_cp");

      var method = getValue("method_cp");
      var newname = getValue("name_cp").trim();
      var safe_newname = "\`" + newname + "\`";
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

      
      echo("prev_df <- utils::head(" + df_name + "[, c(" + quoted_vars.join(", ") + "), drop = FALSE], 50)\n");
      echo("preview_data <- as.data.frame(prev_df %>% dplyr::mutate(" + safe_newname + " = " + calc_code + "))\n");
      
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(dplyr)){stop(" + i18n("Preview not available, because package dplyr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(dplyr)\n");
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
  
      var vars = getCol("vars_cp");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\`" + v + "\`"; });
      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; });
      var raw_vars = getValue("vars_cp");
      var df_name = getDfName(raw_vars, "df_cp");

      var method = getValue("method_cp");
      var newname = getValue("name_cp").trim();
      var safe_newname = "\`" + newname + "\`";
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

      
      if (append == "1") {
          echo("data_score <- " + df_name + " %>% dplyr::mutate(" + safe_newname + " = " + calc_code + ")\n");
      } else {
          echo("data_score <- " + df_name + " %>% dplyr::transmute(" + safe_newname + " = " + calc_code + ")\n");
      }
      
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Create Composite Score results")).print();	
	}
    if(getValue("save_cp.active")) {
      var save_name = getValue("save_cp").replace(/"/g, "\\\"");
      echo("rk.header(\"Composite Score Created: " + save_name + "\", level=3, toc=FALSE)\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var saveCp = getValue("save_cp");
		var saveCpActive = getValue("save_cp.active");
		var saveCpParent = getValue("save_cp.parent");
		// assign object to chosen environment
		if(saveCpActive) {
			echo(".GlobalEnv$" + saveCp + " <- data_score\n");
		}	
	}

}

