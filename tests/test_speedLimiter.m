function tests = test_speedLimiter
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
sourceRoot = fullfile(root,'Additional_Examples',...
    '5_Importing_LegacyCode','Legacy_C_Code');
sources = {'speedLimiter.c','test_speedLimiter.c',...
    fullfile('VS_Project','speedLimiter.c'),...
    fullfile('VS_Project','test_speedLimiter.c'),...
    fullfile('SpeedLimiter_Mex','speedLimiter.c'),...
    fullfile('SpeedLimiter_Sfun','speedLimiter.c'),...
    fullfile('SpeedLimiter_Caller','speedLimiter.c'),...
    fullfile('SLDV_Testing','speedLimiter.c')};
folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
testCase.applyFixture(matlab.unittest.fixtures.PathFixture(folder.Folder));
names = cell(1,numel(sources));
for i = 1:numel(sources)
    names{i} = sprintf('speedLimiter_variant%d',i);
end
testCase.addTeardown(@()clearMex(names));
wrapper = fullfile(sourceRoot,'SpeedLimiter_Mex','speedLimiter_mex.c');
for i = 1:numel(sources)
    mex('-silent','-outdir',folder.Folder,'-output',names{i},...
        wrapper,fullfile(sourceRoot,sources{i}));
end
testCase.TestData.names = names;
end

function testCommandsWithinLimitsAreUnchanged(testCase)
for name = testCase.TestData.names
    verifyEqual(testCase,feval(name{1},1500,500,47.9,112500),1500);
    verifyEqual(testCase,feval(name{1},-1500,500,0.1,112500),-1500);
end
end

function testSaturatedLimitsAreReturnedInRpm(testCase)
ratio = 10*(5-1)/0.25;
force = ratio*10880;
mass = 112500*0.45359237;
distance = 0.01*0.3048;
speedSI = ratio*sqrt(2*(force/mass-9.81)*distance);
expectedRpm = speedSI*60/(2*pi);
for name = testCase.TestData.names
    verifyEqual(testCase,feval(name{1},50000,500,47.99,112500),...
        expectedRpm,'RelTol',1e-10);
    verifyEqual(testCase,feval(name{1},-50000,500,0.01,112500),...
        -expectedRpm,'RelTol',1e-10);
end
end

function testEndpointsAndInteriorCommands(testCase)
for name = testCase.TestData.names
    verifyEqual(testCase,feval(name{1},1500,500,48,112500),0);
    verifyEqual(testCase,feval(name{1},-1500,500,0,112500),0);
    verifyEqual(testCase,feval(name{1},500,0,24,112500),500);
    verifyEqual(testCase,feval(name{1},-500,-500,24,112500),-500);
end
end

function clearMex(names)
clear(names{:});
end
