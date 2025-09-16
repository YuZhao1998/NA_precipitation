clc;
era5_dir = 'E:\Reanaylsis\DATA\ERA5\pre_processing_prec_data\';
plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';

load([era5_dir 'prec_djf_anom.mat']);
% load([era5_dir 'z200_djf_anom.mat']);
% load([era5_dir 'u200_djf_anom.mat']);
% load([era5_dir 'eke200_djf_anom.mat']);
% load([era5_dir 'ivt_djf_anom.mat']);
% 
load([plot_dir 'data_2023.mat']);
% load([plot_dir 'composites.mat']);
% load([plot_dir 'confidence.mat']);
load([plot_dir 'climatology.mat']);
load([plot_dir 'utils.mat']);

%% load obs prec/SST data
% prec = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","precip"); %% mm/day
% prec_ltm = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.1991-2020.ltm.1x1.nc","precip");  
% prec_anom = get_anom_monthly(prec,prec_ltm);
% prec_anom = detrend3(prec_anom);
% lat_cpc  = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","lat");
% lon_cpc  = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","lon");
% [nlon,nlat,~] = size(prec);
% lon_cpc = cat(1,lon_cpc(181:end),lon_cpc(1:180));
% lon_cpc(lon_cpc<0) = 360+lon_cpc(lon_cpc<0);
% prec_anom = cat(1,prec_anom(181:end,:,:),prec_anom(1:180,:,:));
% prec_mm   = movmean(prec_anom(:,:,1:542),3,3);
% prec_djf  = prec_mm(:,:,13:12:end);

prec      = ncread("E:\Reanaylsis\DATA\GPCP\precip.mon.mean.nc","precip"); %% mm/day
prec_ltm  = ncread("E:\Reanaylsis\DATA\GPCP\precip.mon.ltm.1991-2020.nc","precip");  
prec_anom = get_anom_monthly(prec,prec_ltm);
prec_anom = detrend3(prec_anom);
lat_cpc   = ncread("E:\Reanaylsis\DATA\GPCP\precip.mon.mean.nc","lat");
lon_cpc   = ncread("E:\Reanaylsis\DATA\GPCP\precip.mon.mean.nc","lon");
prec_anom_mm = movmean(prec_anom(:,:,1:542),3,3);
prec_djf     = prec_anom_mm(:,:,13:12:end);

era5_dir = 'E:\Reanaylsis\DATA\ERA5\pre_processing_prec_data\';
plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';
load([era5_dir 'indices.mat'], 'nino_ndj', 'pmm_djf', 'mhw_djf', 'en_factor');
%%
en_factor = nino_ndj(end)./mean(nino_ndj(nino_ndj>0.5),'all');
[prec_comp_cti_djf,prec_ci_cti_djf] = var_composite_index_stats(prec_djf.*en_factor,nino_ndj, 1,0.5); %0.5degC
[prec_comp_pmm_djf,prec_ci_pmm_djf] = var_composite_index_stats(prec_djf           ,pmm_djf , 1,0.5); % 0.5 std
[prec_comp_mhw_djf,prec_ci_mhw_djf] = var_composite_index_stats(prec_djf           ,mhw_djf , 1,prctile(mhw_djf,90));

%%

[prec_djf_rmENSO, prec_djf_ENSO] = remove_idx_signal(prec_djf, nino_ndj, 0);
% [prec_djf_rmENSO, prec_djf_ENSO] = remove_idx_signal(prec_djf,nino_ndj);
[prec_comp_pmm_djf_rmENSO,prec_ci_pmm_djf_rmENSO] = ...
                var_composite_index_stats(prec_djf_rmENSO   ,pmm_djf , 1,0.5); % 0.5 std
[prec_comp_mhw_djf_rmENSO,prec_ci_mhw_djf_rmENSO] = ...
                var_composite_index_stats(prec_djf_rmENSO   ,mhw_djf , 1,prctile(mhw_djf,90));
%%
[prec_reg,prec_ci] = var_muti_reg_index_stats(prec_djf, [pmm_djf,mhw_djf,nino_ndj]);
prec_reg_pmm_djf_rmENSO    = prec_reg(:,:,1);
prec_reg_ci_pmm_djf_rmENSO = prec_ci(:,:,1);

% [prec_reg,prec_ci] = var_muti_reg_index_stats(prec_djf, [mhw_djf,nino_ndj]);
prec_reg_mhw_djf_rmENSO    = prec_reg(:,:,2);
prec_reg_ci_mhw_djf_rmENSO = prec_ci(:,:,1);
%%
figure(1);set(gcf,'Position',[50 1200 1000 400]);
clf;
tiledlayout(1,2,'TileSpacing','compact','Padding','tight');

% nexttile(1);
% my_contourf_land(lon_cpc,lat_cpc,prec_comp_pmm_djf,0.525,21,0);
% my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_pmm_djf);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% yticklabels({'','','',' '});
% % cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('a) Precip. comp. PMM',16,225,55);

nexttile(1);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_pmm_djf_rmENSO,0.525,21,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_pmm_djf_rmENSO);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
cb = colorbar('southoutside'); cb.TickLength=0;
yticklabels({'','','',' '});
my_subtitle('a) Precip.* comp. PMM',20,225,55);

% nexttile(3);
% my_contourf_land(lon_cpc,lat_cpc,prec_reg_pmm_djf_rmENSO,0.525,21,0);
% my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_reg_ci_pmm_djf_rmENSO);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% % cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('e) Precip. multi. reg. PMM',16,225,55);


% nexttile(4);
% my_contourf_land(lon_cpc,lat_cpc,prec_comp_mhw_djf,0.525,21,0);
% my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_mhw_djf);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('b) Precip. comp. MHW',16,225,55);

nexttile(2);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_mhw_djf_rmENSO,0.525,21,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_mhw_djf_rmENSO);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
cb = colorbar('southoutside'); cb.TickLength=0;
my_subtitle('b) Precip.* comp. MHW',20,225,55);

% nexttile(6);
% my_contourf_land(lon_cpc,lat_cpc,prec_reg_mhw_djf_rmENSO,0.525,21,0);
% my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_reg_ci_mhw_djf_rmENSO);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('f) Precip. multi. reg. MHW',16,225,55);


setMyColormap('MPL_BrBG',21);
%% add  prec_key_regions
function add_prec_key_region(lon_ens,lat_ens,prec_box)
% plot([235 250 250 235 235], [40 40 48 48 40], 'k-', 'LineWidth', 2);
% plot([238 255 255 238 238], [39 39 25 25 39], 'k-', 'LineWidth', 2);
% plot([255 278 288 268 255], [31 31 40 40 31], 'k-', 'LineWidth', 2);
% plot([260 268 283 275 260], [31 31 40 40 31], 'k-', 'LineWidth', 2);
    for k=1:size(prec_box,3)
        contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=[0 0 0]);
    end
end