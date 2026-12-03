"""Decode the ISM macro pad's default boot-keyboard reports."""

from dataclasses import dataclass


def _function_key(usage: int) -> int:
    if 0x3A <= usage <= 0x45:
        return usage - 0x3A + 1
    if 0x68 <= usage <= 0x6B:
        return usage - 0x68 + 13
    raise ValueError(f"unexpected macro pad usage 0x{usage:02x}")


@dataclass(frozen=True)
class KeyChanges:
    pressed: tuple[int, ...]
    released: tuple[int, ...]


class ReportTracker:
    """Track newly pressed and released keys across consecutive reports."""

    def __init__(self):
        self._keys: set[int] = set()

    def feed(self, report: bytes) -> KeyChanges:
        if not isinstance(report, bytes) or len(report) != 8:
            raise ValueError("expected exactly one eight-byte boot keyboard report")
        if report[0] or report[1]:
            raise ValueError("default macro pad reports contain no modifier or reserved bits")
        keys = {_function_key(usage) for usage in report[2:] if usage}
        changes = KeyChanges(tuple(sorted(keys - self._keys)), tuple(sorted(self._keys - keys)))
        self._keys = keys
        return changes

    def reset(self) -> KeyChanges:
        """Release tracked keys when the host disconnects or resets input."""
        changes = KeyChanges((), tuple(sorted(self._keys)))
        self._keys.clear()
        return changes
