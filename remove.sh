# Puts the phone's settings back and uninstalls Red Button. From a computer: adb shell < remove.sh
P=me.vinspee.redbutton
S=$(settings get secure enabled_accessibility_services)
settings put secure enabled_accessibility_services "$(echo "$S" | tr ':' '\n' | grep -v "^$P/" | tr '\n' ':' | sed 's/:$//')"
pm uninstall $P
case "$(getprop ro.product.manufacturer | tr A-Z a-z)" in
  unihertz)
    settings delete system func1_programmable_key_enable > /dev/null
    echo "The red key is back to what Settings says." ;;
esac
exit
