clc;
%% prec key regions
datapath = 'E:\cesm_data\cesm2.1.4\ensmean\';
ctrlname = 'ensmean.agcm_control_2year.cam.h0.PREC.nc';
lat_ens  = ncread([datapath,ctrlname],"lat");
lon_ens  = ncread([datapath,ctrlname],"lon");


prec_box = zeros(144,96,4);
prec_box( 95:100,68:76,1)=1; %PNW 
prec_box( 98:106,60:66,2)=1; %MX
prec_box(106:112,65:69,3)=1; %ORV
prec_box(113:117,68:72,4)=1; %NEUS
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
% prec_anom = cat(1,prec_anom(181:end,:,:),prec_anom(1:180,:,:));%
% prec_anom_mm = movmean(prec_anom,3,3);
% prec_djf     = prec_anom_mm(:,:,13:12:end);

datadir = 'E:\Reanaylsis\DATA\ERSSTV5\';
ersst = ncread([datadir,'sst.mnmean.nc'],'sst');
ersst_ltm = ncread([datadir,'sst.mon.ltm.1991-2020.nc'],'sst');
ersst_anom= get_anom_monthly(ersst(:,:,1500+1:end),ersst_ltm);
ersst_anom= detrend3(ersst_anom);
lat_sst = ncread([datadir,'sst.mnmean.nc'],'lat');
lon_sst = ncread([datadir,'sst.mnmean.nc'],'lon');

nino34     = get_selbox_var_index(lon_sst,lat_sst,ersst_anom(:,:,1:542),190,240,-5,5,0,0);
nino34_mm  = movmean(nino34,3,1); 
nino34_ndj = nino34_mm(12:12:end);  %% select NDJ for el nino years

nino1 = get_selbox_var_index(lon_sst,lat_sst,ersst_anom(:,:,1:542),270,280,-10,0,0,0); %% 0°-10°S, 90°W-80°W
nino1_mm  = movmean(nino1,3,1);  nino1_ndj = nino1_mm(12:12:end);
nino4 = get_selbox_var_index(lon_sst,lat_sst,ersst_anom(:,:,1:542),160,210,-5, 5,0,0); %% 5°N-5°S, 160°E-150°W
nino4_mm  = movmean(nino4,3,1);  nino4_ndj = nino4_mm(12:12:end);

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

[prec_comp_cti_djf,prec_ci_cti_djf] = var_composite_index_stats(prec_djf,nino34_ndj,1,0.5);

nino34_ndj_tmp = zeros(size(nino34_ndj));
nino34_ndj_tmp(nino1_ndj>nino4_ndj) = nino34_ndj(nino1_ndj>nino4_ndj);
[prec_comp_ep_djf,prec_ci_ep_djf] = var_composite_index_stats(prec_djf,nino34_ndj_tmp,1,0.5);

nino34_ndj_tmp = zeros(size(nino34_ndj));
nino34_ndj_tmp(nino1_ndj<nino4_ndj) = nino34_ndj(nino1_ndj<nino4_ndj);
[prec_comp_cp_djf,prec_ci_cp_djf] = var_composite_index_stats(prec_djf,nino34_ndj_tmp,1,0.5);

prec_djf_23win = prec_djf(:,:,end);
% en_factor      = nino34_ndj(end)./mean(nino34_ndj(nino34_ndj>0.5),'all');
%%
figure(1);set(gcf,'Position',[50 100 800 650]);
clf;
tiledlayout(2,2,'TileSpacing','compact','Padding','tight');

% nexttile(1);
% my_contourf_land(lon_cpc,lat_cpc,prec_comp_cti_djf,0.5,11,0);
% my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_cti_djf);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('a) Precip. comp. El Niño',16,225,55);

nexttile(1);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_cp_djf,0.5,11,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_cp_djf);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
cb = colorbar('southoutside'); cb.TickLength=0;
my_subtitle('a) Precip. comp. CP-El Niño',16,225,55);

nexttile(2);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_ep_djf,0.5,11,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_ep_djf);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
cb = colorbar('southoutside'); cb.TickLength=0;
my_subtitle('b) Precip. comp. EP-El Niño',16,225,55);


% nexttile(4);
% my_contourf_land(lon_cpc,lat_cpc,prec_djf_23win-prec_comp_cti_djf.*en_factor,1.05,21,0);
% hold on;setmycontourfdetails_us; grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
% cb = colorbar('southoutside'); cb.TickLength=0;
% my_subtitle('d) Precip. deviation (2023 Winter, a)',16,225,55);
% yticklabels({'','','',' '});


nexttile(3);
my_contourf_land(lon_cpc,lat_cpc,prec_djf_23win-prec_comp_cp_djf.*en_factor,1.05,21,0);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([])
cb = colorbar('southoutside'); cb.TickLength=0;
my_subtitle('c) Precip. deviation (2023 Winter, a)',16,225,55);
yticklabels({'','','',' '});

nexttile(4);
my_contourf_land(lon_cpc,lat_cpc,prec_djf_23win-prec_comp_ep_djf.*en_factor,1.05,21,0);
hold on;setmycontourfdetails_us; grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box); xticklabels([]); yticklabels([]);
cb = colorbar('southoutside'); cb.TickLength=0;
my_subtitle('d) Precip. deviation (2023 Winter, b)',16,225,55);

setMyColormap('MPL_BrBG',21);

% yticklabels({' ',' ',' ',' '});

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