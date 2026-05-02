pragma Singleton

import QtQuick 2.15

QtObject {
    // Single source of truth: an array of objects
    // Example item: { screen: "primary", type: "wall" }
    property var activeEffects: []
    property int id: 0

    // --- Helper Methods to keep the logic clean ---

    function addEffect(screen, type, caller) {
        // Check if this exact combo already exists
        let exists = activeEffects.some(e => e.screen === screen && e.type === type);
        if (!exists) {
            activeEffects = activeEffects.concat([
                {
                    id: id,
                    screen: screen,
                    type: type,
                    caller: caller
                }
            ]);
            id++;
            return id - 1;
        }
    }

    function removeEffect(screen, type) {
        activeEffects = activeEffects.filter(e => !(e.screen === screen && e.type === type));
    }

    function hasEffect(screen, type) {
        return activeEffects.some(e => e.screen === screen && e.type === type);
    }

    // --- The "Public" API (what your UI calls) ---
    function toggle(screen, type, caller = null) {
        if (hasEffect(screen, type))
            removeEffect(screen, type);
        else
            return addEffect(screen, type, caller);
    }
    function removeWithCaller(screen, type) {
        const index = activeEffects.findIndex(e => e.screen === screen && e.type === type);
        if (index !== -1) {
            const effect = activeEffects[index];
            const callerId = effect.caller;
            // 1. Remove current
            removeEffect(screen, type);
            // 2. If there was a caller, find them and remove them too
            if (callerId !== undefined) {
                const parent = activeEffects.find(e => e.id === callerId);
                if (parent)
                    removeEffect(parent.screen, parent.type);
            }
        }
    }
    function get(screen, type) {
        return hasEffect(screen, type);
    }
}
