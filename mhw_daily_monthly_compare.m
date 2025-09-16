clc;
%% load daily sst anomly data
nwp_oisst = ncread('nwp.sst.day.anom.1981_2024.nc','anom');
lat_oisst = ncread('E:\Reanaylsis\DATA\noaa_oisstv2\nwp.sst.day.anom.1981_2024.nc','lat');
lon_oisst = ncread('E:\Reanaylsis\DATA\noaa_oisstv2\nwp.sst.day.anom.1981_2024.nc','lon');

%% oisst start form 1981-09-01
time_vec = datetime(1981,9,1):datetime(2024,12,31);

%% get 90th percentile of whole time period
% Remove leap year Feb 29 data
day_of_year = day(time_vec, 'dayofyear');
years = year(time_vec);
is_leap = mod(years, 4) == 0 & (mod(years, 100) ~= 0 | mod(years, 400) == 0);
leap_year_mask = (day_of_year == 60) & is_leap; % Feb 29 in leap years
% Remove Feb 29 data
nwp_oisst(leap_year_mask) = [];
time_vec(leap_year_mask) = [];
% Recalculate day of year after removing Feb 29
day_of_year = day(time_vec, 'dayofyear');
years = year(time_vec);
% Adjust day numbers for leap years (shift days after Feb 28 back by 1)
is_leap = mod(years, 4) == 0 & (mod(years, 100) ~= 0 | mod(years, 400) == 0);
day_of_year(is_leap & day_of_year > 59) = day_of_year(is_leap & day_of_year > 59) - 1;

nwp_oisst = (0.6.*detrend(nwp_oisst)+0.4.*nwp_oisst);
%% Calculate climatological daily 90th percentile (day of year basis)
% This calculates 90th percentile for each day of year (1-365) across all years
climatological_90th = zeros(365, 1);

for doy = 1:365
    % Find all days with this day of year
    doy_indices = find(day_of_year == doy);
    if ~isempty(doy_indices)
        % Extract values for this day of year across all years
        doy_values = nwp_oisst(doy_indices);
        % Remove NaN values
        valid_values = doy_values(~isnan(doy_values));
        
        if length(valid_values) >= 5  % Need sufficient data points
            climatological_90th(doy) = prctile(valid_values, 90);
        else
            climatological_90th(doy) = NaN;
        end
    else
        climatological_90th(doy) = NaN;
    end
end
%% apply 15-day movmean for 90 percentile
extended_data = [climatological_90th(end-30:end); climatological_90th; climatological_90th(1:31)];
extended_smooth = movmean(extended_data, 15, 'omitnan');
clm_90th_smooth = extended_smooth(32:end-31);%% load daily sst anomaly data

%% check star form 1982
clm_90th_smooth_long = repmat(clm_90th_smooth,[1,43]);
clm_90th_smooth_long = clm_90th_smooth_long(:);
nwp_oisst_cut        = nwp_oisst(123:end);

area_mhw  = nan(length(nwp_oisst_cut),2);
olrarea_test = clm_90th_smooth_long;         
olrarea_test(olrarea_test<-0.02) = nan; area_mhw(:,1) = olrarea_test;
olrarea_test = nwp_oisst_cut-clm_90th_smooth_long; 
olrarea_test(olrarea_test<-0.02) = nan; area_mhw(:,2) = olrarea_test;


clf;
clf; tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile;
ap = area(1982:1/365:2025-1/365,area_mhw,"FaceAlpha",0.5,'FaceColor','w','EdgeColor','none'); hold on; 
ap(1).FaceColor='w';ap(2).FaceColor = [0.9 0.2 0.2];
plot(1982:1/365:2025-1/365,nwp_oisst_cut,'-r','LineWidth',2); hold on;
plot(1982:1/365:2025-1/365,clm_90th_smooth_long,'LineWidth',2);
xlim([1991-30/365 1991+59/365])
xticks([1991-30/365,1991,1991+31/365,1991+59/365]);xticklabels([]); ylim([0 2]);
my_subtitle('a) 1990 Winter MHW',20,1991-30/365,2);

nexttile;
ap = area(1982:1/365:2025-1/365,area_mhw,"FaceAlpha",0.5,'FaceColor','w','EdgeColor','none'); hold on; 
ap(1).FaceColor='w';ap(2).FaceColor = [0.9 0.2 0.2];
plot(1982:1/365:2025-1/365,nwp_oisst_cut,'-r','LineWidth',2); hold on;
plot(1982:1/365:2025-1/365,clm_90th_smooth_long,'LineWidth',2);
xlim([2011-30/365 2011+59/365])
xticks([2011-30/365,2011,2011+31/365,2011+59/365]);xticklabels([]); ylim([0 2]);
my_subtitle('b) 2010 Winter MHW',20,2011-30/365,2);

nexttile;
ap = area(1982:1/365:2025-1/365,area_mhw,"FaceAlpha",0.5,'FaceColor','w','EdgeColor','none'); hold on; 
ap(1).FaceColor='w';ap(2).FaceColor = [0.9 0.2 0.2];
plot(1982:1/365:2025-1/365,nwp_oisst_cut,'-r','LineWidth',2); hold on;
plot(1982:1/365:2025-1/365,clm_90th_smooth_long,'LineWidth',2);
xlim([2022-30/365 2022+59/365])
xticks([2022-30/365,2022,2022+31/365,2022+59/365]);xticklabels([]); ylim([0 2]);
my_subtitle('c) 2021 Winter MHW',20,2022-30/365,2);
set(gca,'XTickLabels',{'Dec^0','Jan^{+1}','Feb^{+1}','Mar^{+1}'})

nexttile;
ap = area(1982:1/365:2025-1/365,area_mhw,"FaceAlpha",0.5,'FaceColor','w','EdgeColor','none'); hold on; 
ap(1).FaceColor='w';ap(2).FaceColor = [0.9 0.2 0.2];
plot(1982:1/365:2025-1/365,nwp_oisst_cut,'-r','LineWidth',2); hold on;
plot(1982:1/365:2025-1/365,clm_90th_smooth_long,'LineWidth',2);
xlim([2024-30/365 2024+59/365])
xticks([2024-30/365,2024,2024+31/365,2024+59/365]); ylim([0 2]);
set(gca,'XTickLabels',{'Dec^0','Jan^{+1}','Feb^{+1}','Mar^{+1}'})
my_subtitle('d) 2023 Winter MHW',20,2024-30/365,2);
lg = legend('','MHW','SST','90th percentile','Orientation','horizontal','fontsize',16,'box','off','location','southoutside');
%%
check_pass_90prctle = find(nwp_oisst_cut>=clm_90th_smooth_long);
time_vec_cut        = time_vec(:,123:end)';
% time_vec_cut        = time_vec_cut(check_pass_90prctle,:);
%% check every year winter (djf) pass prctile ratio
winter_ratios = [];
years_list = 1982:2023; % Start from 1982 since we need Dec 1982

for yr = years_list
    % Winter DJF: Dec of (yr), Jan and Feb of yr+1
    winter_mask = ((year(time_vec_cut) == yr) & (month(time_vec_cut) == 12)) | ...
                  ((year(time_vec_cut) == yr+1) & (month(time_vec_cut) <= 2));
    
    winter_indices = find(winter_mask);
    total_winter_days = length(winter_indices);
    
    if total_winter_days > 0
        % Count how many of these winter indices are in check_pass_90prctle
        winter_pass_days = sum(ismember(winter_indices, check_pass_90prctle));
        winter_ratio = winter_pass_days / total_winter_days * 100;
        winter_ratios = [winter_ratios; yr, winter_ratio];
    end
end



