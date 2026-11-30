/* Menu-controlled tracking panel. No floating controller geometry is drawn. */
if (!hasInterface) exitWith {};
disableSerialization;

if (!isNil "A3VRHybrid_trackingDebugDrawEH") then {
    removeMissionEventHandler ["Draw3D", A3VRHybrid_trackingDebugDrawEH];
    A3VRHybrid_trackingDebugDrawEH = nil;
};

private _panel = controlNull;
private _panelDisplay = displayNull;

// Draw controller grip markers in world space while the diagnostic option is
// enabled. These are tracking probes, not final hand meshes.
if (!isNil "A3VRHybrid_trackingDebugDrawEH") then {
    removeMissionEventHandler ["Draw3D", A3VRHybrid_trackingDebugDrawEH];
};
A3VRHybrid_trackingDebugDrawEH = addMissionEventHandler ["Draw3D", {
    if (!(missionNamespace getVariable ["A3VRHybrid_debugEnabled", false]) ||
        {isNull player} || {!alive player}) exitWith {};
    private _sample = missionNamespace getVariable ["A3VRHybrid_tracking", []];
    if (count _sample < 13) exitWith {};
    private _head = _sample param [4, []];
    if (count _head < 5 || {(_head # 0) < 1}) exitWith {};

    private _forward = vectorNormalized (getCameraViewDirection player);
    private _right = vectorNormalized (_forward vectorCrossProduct [0, 0, 1]);
    if (vectorMagnitude _right < 0.1) then {
        _right = vectorNormalized (player vectorRight);
    };
    private _up = vectorNormalized (_right vectorCrossProduct _forward);
    private _headPosition = _head # 2;
    private _origin = eyePos player;

    private _drawGrip = {
        params ["_pose", "_label", "_colour", "_right", "_forward", "_up",
            "_headPosition", "_origin"];
        if (count _pose < 5 || {(_pose # 0) < 1}) exitWith {};
        private _relative = (_pose # 2) vectorDiff _headPosition;
        private _world = _origin
            vectorAdd (_right vectorMultiply (_relative # 0))
            vectorAdd (_forward vectorMultiply (_relative # 1))
            vectorAdd (_up vectorMultiply (_relative # 2));
        drawIcon3D [
            "\a3\ui_f\data\map\markers\military\dot_ca.paa",
            _colour, _world, 0.035, 0.035, 0, _label, 1, 0.035,
            "RobotoCondensedBold", "center"
        ];
        private _direction = _pose # 3;
        private _handUp = _pose # 4;
        private _directionWorld =
            (_right vectorMultiply (_direction # 0))
            vectorAdd (_forward vectorMultiply (_direction # 1))
            vectorAdd (_up vectorMultiply (_direction # 2));
        private _upWorld =
            (_right vectorMultiply (_handUp # 0))
            vectorAdd (_forward vectorMultiply (_handUp # 1))
            vectorAdd (_up vectorMultiply (_handUp # 2));
        drawLine3D [_world,
            _world vectorAdd (_directionWorld vectorMultiply 0.12), _colour];
        drawLine3D [_world,
            _world vectorAdd (_upWorld vectorMultiply 0.08), [1, 0.85, 0.2, 1]];
    };

    [_sample param [11, []], "LEFT GRIP",
        [0.2, 0.65, 1, 1], _right, _forward, _up, _headPosition, _origin]
        call _drawGrip;
    [_sample param [12, []], "RIGHT GRIP",
        [1, 0.35, 0.25, 1], _right, _forward, _up, _headPosition, _origin]
        call _drawGrip;
}];

while {true} do {
    private _enabled = missionNamespace getVariable [
        "A3VRHybrid_debugEnabled", false];
    if (!_enabled) then {
        if (!isNull _panel) then {ctrlDelete _panel;};
        _panel = controlNull;
        _panelDisplay = displayNull;
    } else {
        private _targetDisplay = findDisplay 46;
        if (isNull _targetDisplay) then {
            private _displays = allDisplays select {!isNull _x};
            if (count _displays > 0) then {
                _targetDisplay = _displays # ((count _displays) - 1);
            };
        };
        if (!isNull _targetDisplay && {
            isNull _panel || {_panelDisplay isNotEqualTo _targetDisplay}}) then {
            if (!isNull _panel) then {ctrlDelete _panel;};
            _panel = _targetDisplay ctrlCreate ["RscStructuredText", -1];
            _panel ctrlSetPosition [
                safeZoneX + 0.012 * safeZoneW,
                safeZoneY + 0.075 * safeZoneH,
                0.31 * safeZoneW,
                0.19 * safeZoneH
            ];
            _panel ctrlSetBackgroundColor [0.01, 0.02, 0.03, 0.86];
            _panel ctrlCommit 0;
            _panelDisplay = _targetDisplay;
        };

        if (!isNull _panel) then {
            private _sample = missionNamespace getVariable [
                "A3VRHybrid_tracking", []];
            private _isTracked = {
                params ["_index"];
                count _sample > _index && {
                    private _pose = _sample # _index;
                    _pose isEqualType [] && {count _pose >= 2} &&
                    {(_pose # 0) > 0} && {(_pose # 1) > 0}
                }
            };
            private _headOk = [4] call _isTracked;
            private _leftOk = [5] call _isTracked;
            private _rightOk = [6] call _isTracked;
            private _leftGripOk = [11] call _isTracked;
            private _rightGripOk = [12] call _isTracked;
            private _controller = if (count _sample > 8) then {
                _sample # 8
            } else {[0, 0, 0, 0, 0]};
            private _buttons = if (count _controller > 2) then {
                round (_controller # 2)
            } else {0};
            private _settings = "A3VRHybridCore" callExtension "settings";
            private _statusColor = {
                params ["_ok"];
                ["#FF6B6B", "#62FF91"] select _ok
            };
            private _text = format [
                "<t size='1.10' color='#38DFFF'>A3VR TRACKING DIAGNOSTIC</t><br/>" +
                "HMD: <t color='%1'>%2</t>   AIM L/R: <t color='%3'>%4</t> / <t color='%5'>%6</t><br/>" +
                "GRIP L/R: <t color='%7'>%8</t> / <t color='%9'>%10</t><br/>" +
                "Move: %11 / %12   Turn: %13 / %14   Buttons: %15<br/>" +
                "<t size='0.82' color='#B8C7D1'>%16</t>",
                [_headOk] call _statusColor,
                ["LOST", "TRACKED"] select _headOk,
                [_leftOk] call _statusColor,
                ["LOST", "TRACKED"] select _leftOk,
                [_rightOk] call _statusColor,
                ["LOST", "TRACKED"] select _rightOk,
                [_leftGripOk] call _statusColor,
                ["LOST", "TRACKED"] select _leftGripOk,
                [_rightGripOk] call _statusColor,
                ["LOST", "TRACKED"] select _rightGripOk,
                if (count _controller > 0) then {_controller # 0} else {0},
                if (count _controller > 1) then {_controller # 1} else {0},
                if (count _controller > 3) then {_controller # 3} else {0},
                if (count _controller > 4) then {_controller # 4} else {0},
                _buttons, _settings
            ];
            _panel ctrlSetStructuredText parseText _text;
        };
    };
    uiSleep 0.10;
};
