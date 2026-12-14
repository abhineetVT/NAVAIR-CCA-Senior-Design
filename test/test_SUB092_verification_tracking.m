function tests = test_SUB092_verification_tracking
%TEST_SUB092_VERIFICATION_TRACKING  SUB-092: Requirements verification tracking. Every SYS and SUB requirement shall carry a verification method and criteria, and numeric requirements shall be checked automatically against the current sizing results (unit tests in test/, run with runtests) at each review.
%   Verification method in requirements.slreqx: Inspection.
%   Verification criteria: runtests('test') results saved for each review.
%   Systems & Safety (K. Kulkarni). Run with runtests("test").
tests = functiontests(localfunctions);
end

function testEveryRequirementHasVerification(testCase)
R = readRequirements(testCase);
active = ~ismember(R.Status, ["Not applicable", "Superseded"]) & startsWith(R.ID, ["SYS-", "SUB-"]);
noMethod = R.ID(active & strlength(R.VerificationMethod) == 0);
noCrit = R.ID(active & strlength(R.VerificationCriteria) == 0);
verifyEmpty(testCase, noMethod, ['No verification method: ' strjoin(noMethod, ', ')]);
verifyEmpty(testCase, noCrit, ['No verification criteria: ' strjoin(noCrit, ', ')]);
end

function testUnitTestExistsWhereCriteriaSaySo(testCase)
R = readRequirements(testCase);
need = R.ID(contains(R.VerificationCriteria, 'unit test'));
have = listTestIds();
missing = setdiff(need, have);
verifyEmpty(testCase, missing, ['Criteria point to a unit test that does not exist: ' strjoin(missing, ', ')]);
end

function testEveryTestPointsAtALiveRequirement(testCase)
R = readRequirements(testCase);
have = listTestIds();
unknown = setdiff(have, R.ID);
verifyEmpty(testCase, unknown, ['Test files for IDs not in requirements.slreqx: ' strjoin(unknown, ', ')]);
dead = intersect(have, R.ID(ismember(R.Status, ["Not applicable", "Superseded"])));
verifyEmpty(testCase, dead, ['Tests for Not applicable or Superseded requirements: ' strjoin(dead, ', ')]);
end

function ids = listTestIds()
% test_SYS045_cyber_survivability.m -> "SYS-045"
f = dir(proj_path('test', 'test_*.m'));
tok = regexp({f.name}, '^test_(SYS|SUB|FT|RFP)(\d+)_', 'tokens', 'once');
tok = tok(~cellfun(@isempty, tok));
ids = unique(string(cellfun(@(t) [t{1} '-' t{2}], tok, 'UniformOutput', false)));
end

function T = readRequirements(testCase)
% Reads requirements.slreqx directly (a zip holding slrequirements/data.xml),
% so this test runs without the Requirements Toolbox.
tmp = tempname;
mkdir(tmp);
testCase.addTeardown(@() rmdir(tmp, 's'));
unzip(proj_path('requirements', 'requirements.slreqx'), tmp);
xml = fileread(fullfile(tmp, 'slrequirements', 'data.xml'));
items = regexp(xml, '<items type="datamodel\.MwRequirement".*?</items>', 'match');
n = numel(items);
ID = strings(n,1); Status = strings(n,1); VerificationMethod = strings(n,1); VerificationCriteria = strings(n,1);
for k = 1:n
    id = regexp(items{k}, '<customId>([^<]*)</customId>', 'tokens', 'once');
    if ~isempty(id), ID(k) = id{1}; end
    pairs = regexp(items{k}, '<value>([^<]*)</value>\s*<name>([^<]*)</name>', 'tokens');
    for p = pairs
        switch p{1}{2}
            case 'Status',               Status(k) = p{1}{1};
            case 'VerificationMethod',   VerificationMethod(k) = p{1}{1};
            case 'VerificationCriteria', VerificationCriteria(k) = p{1}{1};
        end
    end
end
T = table(ID, Status, VerificationMethod, VerificationCriteria);
T = T(strlength(T.ID) > 0, :);
end
