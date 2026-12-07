"""Keep the two main home-directory mounts at the bottom of Ranger."""

import os

from ranger.container.directory import Directory
from ranger.gui.context import Context
from ranger.gui.widgets import browsercolumn


HOME_DIRECTORY = os.path.realpath(os.path.expanduser("~"))
PINNED_MOUNTS = {
    "Secondary-HDD": 0,
    "Kingston": 1,
}

# Ranger only defines built-in color context keys. Provide one for this plugin.
Context.pinned_mount = False

original_sort = Directory.sort


def sort_with_pinned_mounts(directory):
    original_sort(directory)

    if (
        directory.files_all is None
        or os.path.realpath(directory.path) != HOME_DIRECTORY
    ):
        return

    directory.files_all.sort(
        key=lambda entry: (
            entry.basename in PINNED_MOUNTS,
            PINNED_MOUNTS.get(entry.basename, 0),
        )
    )
    directory.refilter()


Directory.sort = sort_with_pinned_mounts

original_draw_hook = browsercolumn.hook_before_drawing


def draw_pinned_mounts(fsobject, color_list):
    fsobject, color_list = original_draw_hook(fsobject, color_list)
    parent_directory = os.path.dirname(os.path.normpath(fsobject.path))

    if (
        fsobject.is_directory
        and parent_directory == HOME_DIRECTORY
        and fsobject.basename in PINNED_MOUNTS
    ):
        color_list.append("pinned_mount")

    return fsobject, color_list


browsercolumn.hook_before_drawing = draw_pinned_mounts
