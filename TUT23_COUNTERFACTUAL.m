%% TUT23_COUNTERFACTUAL.m
% Counterfactual monetary and fiscal policy scenarios for the CEMAC
% multi-country semi-structural model (RISE toolbox).
%
% Reconstructed from the printed listing (TUT23_COUNTERFACTUAL_listing.pdf,
% 23/02/2023). Requires:
%   - RISE toolbox on the MATLAB path
%   - TUT14_CEMAC_GLOBAL_DATA.mat  (model object mglobal3 + data)
%   - TUT22_FILTER.mat             (Kalman-filter output: filtration)
% These .mat files are not included in this repository.
%
% Scenarios (simulated over 2020Q3-2022Q4, ncond = 10 quarters):
%   0. rsmpl              : resampled history (smoothed shocks replayed)
%   1. neutral_policy     : policy rate (TIAO) held at its 2020Q2 level
%   2. fiscal_cons        : observed TIAO + public-spending growth -1 pp
%   3. fiscal_credibility : observed TIAO + lower sovereign risk premia

%% Housekeeping
clear
clc
close all

home()

%%
load TUT14_CEMAC_GLOBAL_DATA
load TUT22_FILTER

%% RESAMPLING
% Replay the smoothed shocks from the first period to rebuild history
exo_names = get(mglobal3,'exo_list');
start     = filtration.smoothed_variables.IPOLICY.start;
newdb     = [];

for iv = 1:numel(exo_names)
    v  = exo_names{iv};
    di = double(filtration.smoothed_shocks.(v));
    newdb = [newdb, di]; %#ok<AGROW>
end

allvarList = exo_names;
endo_names = get(mglobal3,'endo_list');

for iv = 1:numel(endo_names)
    v  = endo_names{iv};
    di = double(filtration.smoothed_variables.(v));
    di(2:end) = nan;
    newdb = [newdb, di]; %#ok<AGROW>
end

allvarList = [allvarList, endo_names];

newdb = ts.fold(start, ts(start, newdb, allvarList));

rsmpl = simulate(mglobal3, 'simul_historical_data', newdb, ...
    'forecast_cond_exo_vars', exo_names, ...
    'simul_periods', newdb.NumberOfPages-1);

%% SIMULATION DATABASE
% - Historical data identical up to the end of history
% - Conditions are imposed on the TIAO and on the shocks over the horizon

%% Set historical database
clc
shocksl   = filtration.smoothed_shocks;
allshocks = mglobal3.exogenous.name;

allvarList = get(mglobal3,'endo_list');

for ii = 1:numel(allvarList)
    v = allvarList{ii};
    simdb.(v) = filtration.smoothed_variables.(v)('2006Q1:2020Q2');
end

%%
endhist = simdb.BLT_TCD.finish;

for shok = 1:numel(allshocks)
    name = allshocks{shok};
    simdb.(name) = shocksl.(name)('2006Q1:2020Q2');
end

%% Reshape the database to hold forecasts and simulations
clc
ncond    = 10;        % forecast horizon (quarters)
end_hist = '2020Q2';  % last observation

fields = fieldnames(simdb);
for ifield = 1:numel(fields)
    name = fields{ifield};
    data = simdb.(name).data;
    if ifield == 1
        [nr, nc] = size(data);
        % 3-D array: page 1 = observed data, pages 2.. = conditions
        proto    = cat(3, data, nan(nr, nc, ncond));
        proto_ts = ts(simdb.(name).start, proto);
    end
    proto(:,:,1)   = data;
    proto_ts.data  = proto;
    simdb.(name)   = proto_ts;
end

%% ===================== SIM 1: neutral monetary policy =====================
date_debut = 1+1;
simdb.IPOLICY(endhist,1,date_debut:(ncond+date_debut+1)) = rsmpl.IPOLICY('2020Q2').data';

% Shocks: replay the resampled shocks over the horizon
shockList = get(mglobal3,'exo_list');
for jj = 1:numel(shockList)
    shkname = shockList{jj};
    simdb.(shkname)(endhist,1,2:11) = rsmpl.(shkname)('2020Q3:2022Q4').data';
end
simdb.EIPOLICY_SE1(endhist,1,2:11) = nan;   % let the policy shock adjust

neutral_policy = simulate(mglobal3, 'simul_periods', ncond, ...
    'simul_historical_data', simdb, ...
    'simul_shock_uncertainty', false, ...
    'forecast_cond_exo_vars', get(mglobal3,'exo_list'), ...
    'forecast_cond_endo_vars', {'IPOLICY'}, ...
    'simul_to_time_series', true, 'simul_anticipate_zero', true);

%% Quick plots - SIM 1
close all
plot([100*neutral_policy.IPOLICY('2020Q3:2022Q4')     100*rsmpl.IPOLICY('2020Q3:2022Q4')])
plot([100*neutral_policy.IINTERBANK('2020Q3:2022Q4')  100*rsmpl.IINTERBANK('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_CMR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CMR('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_CAR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CAR('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_CNG('2020Q3:2022Q4')  100*rsmpl.ITBILL_CNG('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_GAB('2020Q3:2022Q4')  100*rsmpl.ITBILL_GAB('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_GEQ('2020Q3:2022Q4')  100*rsmpl.ITBILL_GEQ('2020Q3:2022Q4')])
plot([100*neutral_policy.ITBILL_TCD('2020Q3:2022Q4')  100*rsmpl.ITBILL_TCD('2020Q3:2022Q4')])
plot([100*neutral_policy.YGAP_CMR('2020Q3:2022Q4')    100*rsmpl.YGAP_CMR('2020Q3:2022Q4')])
plot([100*neutral_policy.DEBT_CMR('2020Q3:2022Q3')    100*rsmpl.DEBT_CMR('2020Q3:2022Q3')])
plot([100*neutral_policy.GG_CMR('2020Q3:2022Q3')      100*rsmpl.GG_CMR('2020Q3:2022Q3')])

%% ================ SIM 2: observed TIAO + fiscal consolidation ================
simdb2 = simdb;
simdb2.IPOLICY(endhist,1,2:11) = rsmpl.IPOLICY('2020Q3:2022Q4').data';

% Public spending growth 1 percentage point lower in every country
simdb2.GG_CMR(endhist,1,2:11) = rsmpl.GG_CMR('2020Q3:2022Q4').data' - 0.01;
simdb2.GG_CAR(endhist,1,2:11) = rsmpl.GG_CAR('2020Q3:2022Q4').data' - 0.01;
simdb2.GG_CNG(endhist,1,2:11) = rsmpl.GG_CNG('2020Q3:2022Q4').data' - 0.01;
simdb2.GG_GAB(endhist,1,2:11) = rsmpl.GG_GAB('2020Q3:2022Q4').data' - 0.01;
simdb2.GG_GEQ(endhist,1,2:11) = rsmpl.GG_GEQ('2020Q3:2022Q4').data' - 0.01;
simdb2.GG_TCD(endhist,1,2:11) = rsmpl.GG_TCD('2020Q3:2022Q4').data' - 0.01;

for jj = 1:numel(shockList)
    shkname = shockList{jj};
    simdb2.(shkname)(endhist,1,2:11) = rsmpl.(shkname)('2020Q3:2022Q4').data';
end
simdb2.EIPOLICY_SE1(endhist,1,2:11)  = nan;
simdb2.EGGAP_SC1_CMR(endhist,1,2:11) = nan;
simdb2.EGGAP_SC1_CAR(endhist,1,2:11) = nan;
simdb2.EGGAP_SC1_CNG(endhist,1,2:11) = nan;
simdb2.EGGAP_SC1_GAB(endhist,1,2:11) = nan;
simdb2.EGGAP_SC1_GEQ(endhist,1,2:11) = nan;
simdb2.EGGAP_SC1_TCD(endhist,1,2:11) = nan;

fiscal_cons = simulate(mglobal3, 'simul_periods', ncond, ...
    'simul_historical_data', simdb2, ...
    'simul_shock_uncertainty', false, ...
    'forecast_cond_exo_vars', get(mglobal3,'exo_list'), ...
    'forecast_cond_endo_vars', {'IPOLICY','GG_CMR','GG_CAR','GG_CNG','GG_GAB','GG_GEQ','GG_TCD'}, ...
    'simul_to_time_series', true, 'simul_anticipate_zero', true);

%% Quick plots - SIM 2
close all
plot([100*fiscal_cons.IINTERBANK('2020Q3:2022Q4')  100*rsmpl.IINTERBANK('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_CMR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CMR('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_CAR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CAR('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_CNG('2020Q3:2022Q4')  100*rsmpl.ITBILL_CNG('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_GAB('2020Q3:2022Q4')  100*rsmpl.ITBILL_GAB('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_GEQ('2020Q3:2022Q4')  100*rsmpl.ITBILL_GEQ('2020Q3:2022Q4')])
plot([100*fiscal_cons.ITBILL_TCD('2020Q3:2022Q4')  100*rsmpl.ITBILL_TCD('2020Q3:2022Q4')])
plot([100*fiscal_cons.YGAP_CMR('2020Q3:2022Q4')    100*rsmpl.YGAP_CMR('2020Q3:2022Q4')])
plot([100*fiscal_cons.DEBT_CMR('2020Q3:2022Q3')    100*rsmpl.DEBT_CMR('2020Q3:2022Q3')])
plot([100*fiscal_cons.GG_CMR('2020Q3:2022Q3')      100*rsmpl.GG_CMR('2020Q3:2022Q3')])

%% =========== SIM 3: observed TIAO + improved fiscal credibility ===========
simdb3 = simdb;
simdb3.IPOLICY(endhist,1,2:11) = rsmpl.IPOLICY('2020Q3:2022Q4').data';

% Lower sovereign risk premia (CMR -0.5 pp, others -1 pp)
simdb3.PREM_CMR(endhist,1,2:11) = rsmpl.PREM_CMR('2020Q3:2022Q4').data' - 0.005;
simdb3.PREM_CAR(endhist,1,2:11) = rsmpl.PREM_CAR('2020Q3:2022Q4').data' - 0.01;
simdb3.PREM_CNG(endhist,1,2:11) = rsmpl.PREM_CNG('2020Q3:2022Q4').data' - 0.01;
simdb3.PREM_GAB(endhist,1,2:11) = rsmpl.PREM_GAB('2020Q3:2022Q4').data' - 0.01;
simdb3.PREM_GEQ(endhist,1,2:11) = rsmpl.PREM_GEQ('2020Q3:2022Q4').data' - 0.01;
simdb3.PREM_TCD(endhist,1,2:11) = rsmpl.PREM_TCD('2020Q3:2022Q4').data' - 0.01;

for jj = 1:numel(shockList)
    shkname = shockList{jj};
    simdb3.(shkname)(endhist,1,2:11) = rsmpl.(shkname)('2020Q3:2022Q4').data';
end
simdb3.EIPOLICY_SE1(endhist,1,2:11)  = nan;
simdb3.EPREM_SD2_CMR(endhist,1,2:11) = nan;
simdb3.EPREM_SD2_CAR(endhist,1,2:11) = nan;
simdb3.EPREM_SD2_CNG(endhist,1,2:11) = nan;
simdb3.EPREM_SD2_GAB(endhist,1,2:11) = nan;
simdb3.EPREM_SD2_GEQ(endhist,1,2:11) = nan;
simdb3.EPREM_SD2_TCD(endhist,1,2:11) = nan;

fiscal_credibility = simulate(mglobal3, 'simul_periods', ncond, ...
    'simul_historical_data', simdb3, ...
    'simul_shock_uncertainty', false, ...
    'forecast_cond_exo_vars', get(mglobal3,'exo_list'), ...
    'forecast_cond_endo_vars', {'IPOLICY','PREM_CMR','PREM_CAR','PREM_CNG','PREM_GAB','PREM_GEQ','PREM_TCD'}, ...
    'simul_to_time_series', true, 'simul_anticipate_zero', true);

%% Quick plots - SIM 3
close all
plot([100*fiscal_credibility.IINTERBANK('2020Q3:2022Q4')  100*rsmpl.IINTERBANK('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_CMR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CMR('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_CAR('2020Q3:2022Q4')  100*rsmpl.ITBILL_CAR('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_CNG('2020Q3:2022Q4')  100*rsmpl.ITBILL_CNG('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_GAB('2020Q3:2022Q4')  100*rsmpl.ITBILL_GAB('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_GEQ('2020Q3:2022Q4')  100*rsmpl.ITBILL_GEQ('2020Q3:2022Q4')])
plot([100*fiscal_credibility.ITBILL_TCD('2020Q3:2022Q4')  100*rsmpl.ITBILL_TCD('2020Q3:2022Q4')])

%% Inflation gap: neutral vs. actual monetary policy
neutral_gap_inflation = 100*neutral_policy.PI4M_CEMAC - 100*rsmpl.PI4M_CEMAC;
plot(neutral_gap_inflation, 'hline', 0)

%% Save results
save('TUT23_COUNTERFACTUAL', 'neutral_policy', 'neutral_gap_inflation', 'rsmpl', 'simdb')

%% Local functions
function plotfunc = create_plotting_func(db, xrange, d, vList, myLegend) %#ok<DEFNU>
n = nargin;
plotfunc = @engine;
    function engine(name)
        plot(xrange, db.(name), 'LineWidth', 2)
        title(d.(name))
        if n > 3 && strcmp(name, vList{end})
            legend(myLegend)
        end
    end
end
