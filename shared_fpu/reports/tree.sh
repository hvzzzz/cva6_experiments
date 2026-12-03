for f in *.rpt; do
  echo -e "\n========================================================"
  echo "TREE FOR: $f"
  echo "========================================================"
  awk -F'|' '
  /^\|/ {
      # Count indentation spaces to determine hierarchy depth
      match($2, /^ */); ind=RLENGTH;
      # Get clean module name
      name=$2; gsub(/^ *| *$/, "", name);
      
      # Start tracking when we hit cpu_0
      if (name == "cpu_0") { in_cpu=1; base=ind }
      # Stop tracking if we hit another module at the same or higher level (like cpu_debug)
      else if (in_cpu && ind <= base && name != "") { in_cpu=0 }
      
      # Print if inside cpu_0, within a depth of 20 spaces, and ignore Vivado noise
      if (in_cpu && ind <= base + 20 && name !~ /^\(/ && name != "inst" && name != "Nets" && name != "Leaf Cells") {
          print $2 "|" $3
      }
  }' "$f"
done
