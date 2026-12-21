function tests = test_lookupLimits
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
folder = fullfile(root,'Additional_Examples','4_Parsim_DrillingOperations');
testCase.TestData.generated = generateLookup(folder);
testCase.TestData.saved = load(fullfile(folder,'limitsLookup.mat'));
testCase.TestData.raw = load(fullfile(folder,'DrawworksLimitData.mat'));
end

function testGeneratedLimitsStopAtZeroDistance(testCase)
verifyEndpoints(testCase,testCase.TestData.generated);
end

function testSavedLimitsStopAtZeroDistance(testCase)
verifyEndpoints(testCase,testCase.TestData.saved);
end

function testNearZeroRaisingLimitsStartFromRest(testCase)
data = testCase.TestData.generated;
raw = testCase.TestData.raw;
raising = find(raw.spdLimitOut > 0,1,'first');
distance = 0.1;
stoppingDistance = raw.distIn(raising,:);
loads = isfinite(stoppingDistance) & stoppingDistance > distance;
assertTrue(testCase,any(loads));
expected = raw.spdLimitOut(raising)*distance./stoppingDistance(loads);
column = find(abs(data.distRaising-distance) < 1e-12);
assertNumElements(testCase,column,1);
verifyEqual(testCase,data.spdRaising(loads,column),expected(:),'AbsTol',1e-10);
end

function verifyEndpoints(testCase,data)
for direction = {'Raising','Lowering'}
    name = direction{1};
    speeds = data.(['spd' name]);
    distances = data.(['dist' name]);
    column = find(distances == 0);
    assertNumElements(testCase,column,1);
    verifyEqual(testCase,speeds(:,column),zeros(numel(data.loadIn),1));
end
end

function data = generateLookup(folder)
figuresBefore = findall(groot,'Type','figure');
visibility = get(groot,'DefaultFigureVisible');
cleanup = onCleanup(@()restoreGraphics(figuresBefore,visibility));
set(groot,'DefaultFigureVisible','off');
run(fullfile(folder,'simStudy_invertLookup.mlx'));
data = struct('loadIn',loadIn,'distRaising',distRaising,...
    'distLowering',distLowering,'spdRaising',spdRaising,...
    'spdLowering',spdLowering);
end

function restoreGraphics(figuresBefore,visibility)
close(setdiff(findall(groot,'Type','figure'),figuresBefore));
set(groot,'DefaultFigureVisible',visibility);
end
