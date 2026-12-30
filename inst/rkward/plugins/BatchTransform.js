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
  
      var vars = getCol("vars_tr");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\`" + v + "\`"; });
      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; });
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
          var safe_groups = groups.map(function(g) { return "\`" + g + "\`"; });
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
      var name_arg = (naming == "") ? "" : ", .names = \"" + naming + "\"";

      
      var all_cols = groups.concat(vars).filter(function(v, i, a) { return a.indexOf(v) === i; });
      var quoted_all = all_cols.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; });
      echo("prev_df <- utils::head(" + df_name + "[, c(" + quoted_all.join(", ") + "), drop = FALSE], 50)\n");
      if (naming === "") {
          echo("prev_orig <- prev_df[, c(" + quoted_vars.join(", ") + "), drop = FALSE]\n");
          echo("names(prev_orig) <- paste0(names(prev_orig), '_old')\n");
          echo("prev_new <- prev_df" + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + "))" + group_end + "\n");
          echo("preview_data <- as.data.frame(cbind(prev_orig, prev_new))\n");
      } else {
          echo("preview_data <- as.data.frame(prev_df" + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + name_arg + "))" + group_end + ")\n");
      }
      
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
  
      var vars = getCol("vars_tr");
      if (vars.length === 0) return;
      var safe_vars = vars.map(function(v) { return "\`" + v + "\`"; });
      var quoted_vars = vars.map(function(v) { return "'" + v.replace(/'/g, "\\'") + "'"; });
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
          var safe_groups = groups.map(function(g) { return "\`" + g + "\`"; });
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
      var name_arg = (naming == "") ? "" : ", .names = \"" + naming + "\"";

      
      echo("data_tr <- " + df_name + group_start + " %>% dplyr::" + dplyr_verb + "(dplyr::across(c(" + safe_vars.join(", ") + "), " + fn_call + name_arg + "))" + group_end + "\n");
      
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Batch Transform results")).print();	
	}if(getValue("save_tr.active")) { echo("rk.header(\"Batch Transform Created: " + getValue("save_tr") + "\", level=3, toc=FALSE)\n"); }
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var saveTr = getValue("save_tr");
		var saveTrActive = getValue("save_tr.active");
		var saveTrParent = getValue("save_tr.parent");
		// assign object to chosen environment
		if(saveTrActive) {
			echo(".GlobalEnv$" + saveTr + " <- data_tr\n");
		}	
	}

}

