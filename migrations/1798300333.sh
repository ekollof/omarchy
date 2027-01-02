echo "Add switching between users to the bar"

if [[ ! -r $OMARCHY_PATH/shell/plugins/panels/people/manifest.json ]]; then
  echo "Waiting for omarchy to ship the People panel"
  exit 75
fi

# A dev checkout can run ahead of omarchy-settings: stay pending until the
# drop-in lands instead of failing the update on a file it does not ship yet.
if [[ ! -r /etc/tmpfiles.d/omarchy-people.conf ]]; then
  echo "Waiting for omarchy-settings to ship /etc/tmpfiles.d/omarchy-people.conf"
  exit 75
fi

omarchy-shell -q shell rescanPlugins 2>/dev/null || true
omarchy-bar put omarchy.people --section right --index 99

# pacman applies only what is in /usr/lib/tmpfiles.d. The rest waits for a boot.
sudo systemd-tmpfiles --create /etc/tmpfiles.d/omarchy-people.conf
