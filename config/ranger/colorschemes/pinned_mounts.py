"""Ranger colors for pinned mount directories."""

from ranger.colorschemes.default import Default
from ranger.gui.color import BRIGHT, bold, red, reverse


class Scheme(Default):
    def use(self, context):
        foreground, background, attributes = super().use(context)

        if getattr(context, "pinned_mount", False):
            foreground = red + BRIGHT
            attributes = (attributes | bold) & ~reverse

        return foreground, background, attributes
