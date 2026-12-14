function L = fulmar_contingency_logic()
%FULMAR_CONTINGENCY_LOGIC Pre-planned contingency logic of the Fulmar ConOps
%   (SYS-049, SUB-005, SUB-069). Each row is one fault class in one phase and
%   the response the onboard contingency manager selects WITHOUT operator input.
%   Timer values marked TBR are design allocations, to be confirmed in HIL
%   testing (FT-007).
    F = {
    % phase      fault class     trigger                         response                                   opInput
    'launch'     'engine'        'catapult or engine fault'      'abort launch; spare aircraft launches'     false
    'transit'    'navigation'    'GPS denied or jammed'          'continue on INS + vision-aided navigation' false
    'any'        'link'          'all command links lost'        'continue or return to marshal'             false
    'any'        'link'          'link lost, recovery impossible' 'divert or ditch clear of the ship'        false
    'engage'     'weapons-bay'   'no release consent'            'hold weapons; bring back'                  false
    'engage'     'weapons-bay'   'bay door or rack fault'        'close bay; abort attack; bring back'       false
    'any'        'fuel'          'fuel below joker/bingo'        'return to marshal or divert'               false
    'egress'     'engine'        'battle damage or engine fault' 'divert, or ditch clear of the ship'        false
    'recover'    'deck'          'fouled deck or wave-off'       'wave off and re-enter pattern'             false
    'recover'    'navigation'    'no valid JPALS solution'       'hold outside carrier control zone'         false
    };
    L.table = cell2table(F, 'VariableNames', ...
        {'phase','fault','trigger','response','needsOperator'});
    % SYS-049 timing allocation (TBR)
    L.linkLossDetect_s   = 10;   % link-loss declaration timer
    L.decisionLatency_s  = 5;    % contingency selection on the vehicle computer
    % Carrier control zone entry rule (SYS-049)
    L.ccz_entry_requires = {'valid JPALS solution', 'recovery clearance'};
    L.sys049_branches    = {'continue','return to marshal','divert','ditch clear of the ship'};
end
