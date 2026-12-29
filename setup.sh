# Gives Red Button what it needs. It runs on the phone; from a computer, after installing the app:
#   adb shell < setup.sh
P=me.vinspee.redbutton
SVC=$P/$P.PttService
pm path $P > /dev/null || { echo "Install red-button.apk first."; exit 1; }

pm grant $P android.permission.RECORD_AUDIO
pm grant $P android.permission.POST_NOTIFICATIONS   # to say on the screen what went wrong
pm grant $P android.permission.WRITE_SECURE_SETTINGS # to borrow the keyboard's place in apps that need it
ime enable $P/.VoiceIME > /dev/null

# Turn on the accessibility service, and leave the ones that are on already.
S=$(settings get secure enabled_accessibility_services)
case "$S" in
  *"$SVC"*) ;;
  null|"") settings put secure enabled_accessibility_services "$SVC" ;;
  *) settings put secure enabled_accessibility_services "$SVC:$S" ;;
esac
settings put secure accessibility_enabled 1

# Let the red button's own key through. The phone's push-to-talk mode sends broadcasts instead, and Android
# holds those back 500 ms for an app that is not on the screen.
settings put system func1_smartkey_ptt_app_enable 0
settings put system func1_programmable_key_enable 1

echo "Phone:         $(getprop ro.product.model)"
echo "Accessibility: $(settings get secure enabled_accessibility_services)"
echo "Keyboard:      $(settings get secure default_input_method)"
echo "Red button:    $(settings get system func1_programmable_key_enable) (1 is right)"
exit
