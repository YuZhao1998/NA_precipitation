clc;
%%
datapath = 'E:\cesm_data\cesm2.1.4\ensmean\';
ctrlname = 'ensmean.agcm_control_2year.cam.h0.PREC.nc';
lat_ens  = ncread([datapath,ctrlname],"lat");
lon_ens  = ncread([datapath,ctrlname],"lon");
prec_box = zeros(144,96,3);
prec_box(95:101,69:74,1)=1;
% prec_box(95:103,69:74,1)=1;
prec_box(96:103,62:69,3)=1;

i=95+5; % 106-89
for j=65:70
    i=i+1;
    prec_box(i+2:i+4,j,2)=1;
    prec_box(i+4:i+8,j,4)=1;
    prec_box(i+8:i+12,j,5)=1;
end

nlon1 = [ 95, 96,117,113,113];
nlon2 = [100,104,117,117,123];
nlat1 = [68,55,67,67,73];
nlat2 = [76,66,69,72,78];

%% prec/sst data
% prec = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","precip"); %% mm/day
% prec_ltm = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.1991-2020.ltm.1x1.nc","precip");  
% lat_cpc  = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","lat");
% lon_cpc  = ncread("E:\Reanaylsis\DATA\cpc_global\precip.mon.mean.1x1.nc","lon");
% [nlon,nlat,~] = size(prec);
% lon_cpc = cat(1,lon_cpc(181:end),lon_cpc(1:180));
% lon_cpc(lon_cpc<0) = 360+lon_cpc(lon_cpc<0);
% prec_anom = get_anom_monthly(prec,prec_ltm);
% prec_anom = detrend3(prec_anom);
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

datadir = 'E:\Reanaylsis\DATA\ERSSTV5\';
ersst = ncread([datadir,'sst.mnmean.nc'],'sst');
ersst_ltm = ncread([datadir,'sst.mon.ltm.1991-2020.nc'],'sst');
ersst_anom= get_anom_monthly(ersst(:,:,1500+1:end-12),ersst_ltm);
ersst_anom= detrend3(ersst_anom);
lat_sst = ncread([datadir,'sst.mnmean.nc'],'lat');
lon_sst = ncread([datadir,'sst.mnmean.nc'],'lon');
sst_2023 = ersst_anom(:,:,529:529+14);
%% SSTA region/index
sst_2023_pmm_region=zeros(size(ersst_anom));
sst_2023_cti_region=zeros(size(ersst_anom));
sst_2023_cti_region(91:136,42:48,:)=1;
i=118/2; % 106-89
for j=31:39
    i=i-1;
    sst_2023_pmm_region(i*2-5:i*2+15,j,:)=1;
end
sst_2023_pmm = ersst_anom;
sst_2023_pmm((sst_2023_pmm_region)==0)=nan;

pmm = get_selbox_var_index(lon_sst,lat_sst,sst_2023_pmm,180,300,0,40,0,0);
[cti,cti_box] = get_selbox_var_indexNregion(lon_sst,lat_sst,ersst_anom  ,190,240,-5,5,0,1);
[coj,sst_2023_mhw_region] = get_selbox_var_indexNregion(lon_sst,lat_sst,ersst_anom  ,155,190,35,45,0,1);
%%
[pmm,    ~          ] = get_selbox_var_indexNregion(lon_sst,lat_sst,sst_2023_pmm,180,300, 0,40,0,1);
[cti,    cti_region ] = get_selbox_var_indexNregion(lon_sst,lat_sst,ersst_anom  ,190,240, -5,5,0,1);
[mhw,    mhw_region ] = get_selbox_var_indexNregion(lon_sst,lat_sst,ersst_anom  ,155,190,35,45,0,1);
[nino34, nino_region] = get_selbox_var_indexNregion(lon_sst,lat_sst,ersst_anom  ,190,240, -5,5,0,0);

nino34 = movmean(nino34,3);    nino_ndj = nino34(12:12:end);  %% select NDJ for el nino years
pmm_mm = movmean(pmm   ,3);    pmm_djf  = pmm_mm(13:12:end);
mhw_mm = movmean(mhw   ,3);    mhw_djf  = mhw_mm(13:12:end);
%% el nino years
nino34    = get_selbox_var_index(lon_sst,lat_sst,ersst_anom  ,190,240,-5,5,0,0);
nino34     = movmean(nino34,3); 
nino34_ndj = nino34(12:12:end);  %% select NDJ for el nino years
%% djf data/index
en_factor = nino34_ndj(end)./mean(nino34_ndj(nino34_ndj>0.5),'all');
[prec_comp_cti_djf,prec_ci_cti_djf] = var_composite_index_stats(prec_djf.*en_factor,nino34_ndj, 1,0.5); %0.5degC
[prec_comp_pmm_djf,prec_ci_pmm_djf] = var_composite_index_stats(prec_djf           ,pmm_djf , 1,0.5); % 0.5 std
[prec_comp_mhw_djf,prec_ci_mhw_djf] = var_composite_index_stats(prec_djf           ,mhw_djf , 1,prctile(mhw_djf,90));
%%
% era5_dir = 'E:\Reanaylsis\DATA\ERA5\pre_processing_prec_data\';
% plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';
% 
% load([era5_dir 'prec_djf_anom.mat']);
% load([era5_dir 'z200_djf_anom.mat']);
% load([era5_dir 'u200_djf_anom.mat']);
% load([era5_dir 'eke200_djf_anom.mat']);
% load([era5_dir 'ivt_djf_anom.mat']);
% 
% load([plot_dir 'data_2023.mat']);
% load([plot_dir 'composites.mat']);
% load([plot_dir 'confidence.mat']);
% load([plot_dir 'climatology.mat']);
% load([plot_dir 'utils.mat']);
% %%
% [prec_comp,prec_ci] = var_muti_reg_index_stats(prec_djf, [pmm_djf,mhw_djf]);
% 
% % prec_comp_cti_djf = prec_comp(:,:,1).*en_factor;
% prec_comp_pmm_djf = prec_comp(:,:,1);
% prec_comp_mhw_djf = prec_comp(:,:,2);
% 
% % prec_ci_cti_djf = prec_ci(:,:,1);
% prec_ci_pmm_djf = prec_ci(:,:,1);
% prec_ci_mhw_djf = prec_ci(:,:,1);
%%

prec_box = zeros(144,96,4);
prec_box( 95:100,68:76,1)=1; %PNW 
prec_box( 98:106,60:66,2)=1; %MX
prec_box(106:112,65:69,3)=1; %ORV
prec_box(113:117,68:72,4)=1; %NEUS
% prec_box(113:122,73:78,5)=1; %


figure(1);
set(gcf,'Position',[50 100 1200 650]);
clf; tiledlayout(2,3,'TileSpacing','compact','Padding','tight');

nexttile(1);
my_contourf_land(lon_cpc,lat_cpc,prec_djf(:,:,end),1.05,21,0);
hold on;setmycontourfdetails_us(1);grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);
set(gca,'YTickLabels',...
    {' ',' ','',' ',' ',' ',' '});
my_subtitle("a) Precip. in 2023 Winter",20,225,55);
cb = colorbar('southoutside'); cb.TickLength = 0; %cb.Label.String='mm/day';  %cb.Ticks = -1:0.4:1;

nexttile(2);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_cti_djf,1.05,21,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_cti_djf);
hold on;setmycontourfdetails_us(1);grid off; 
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);
my_subtitle("b) Precip. comp. El Niño",20,225,55);
cb = colorbar('southoutside'); cb.TickLength = 0;

nexttile(3);
my_contourf_land(lon_cpc,lat_cpc,prec_djf(:,:,end)-prec_comp_cti_djf,1.05,21,0);
hold on;setmycontourfdetails_us(1);grid off;
% plottracks_clm(all_regional_results)
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]);
my_subtitle("c) Precip. deviation (a - b)",20,225,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 

% load('E:\Reanaylsis\DATA\ERA5\stormtracks\Climate_Weighted_StormTrack_1979-2024.mat')
% smooth_win = 20;
% method = 'unweighted';
% clim_smooth = movmean(movmean(results.(method).climatology_composite, smooth_win, 1), smooth_win, 2);
% lon_grid = 0:0.25:359.75; lat_grid = 0:0.25:90;
% % ax1 = nexttile;
% % my_contourf_land(lon_grid', lat_grid', clim_smooth', 0.1,21); 
% % clim([0 0.1])
% plottracks_2023(all_regional_results,regions,filtered_lons,filtered_lats, ...
%     filtered_2023_lons,filtered_2023_lats);
% add_prec_key_region(lon_ens,lat_ens,prec_box);
% my_subtitle('f) 23win Storm Tracks',20,225,55);grid off;
% % cb = colorbar('southoutside'); cb.TickLength = 0;

ax2=nexttile(4);
my_contourf(lon_sst,lat_sst,mean(sst_2023(:,:,12:14),3),2.1,21,0);
xlim([120 280]); ylim([-15 65]);grid off;
my_subtitle('d) SST 23win',18,120,65);
xticklabels([]);yticklabels([]);
contour(lon_sst,lat_sst,sst_2023_pmm_region(:,:,1)','color',[0.5 0.8 0.5],LevelList=1,linewidth=2);
contour(lon_sst,lat_sst,cti_box(:,:,1)','color',[0.9 0.5 0.5],LevelList=1,linewidth=2);
contour(lon_sst,lat_sst,sst_2023_mhw_region(:,:,1)','color',[0.5 0.5 0.7],LevelList=1,linewidth=2);
overlap_landarea([1 1 1]); cb = colorbar('southoutside'); cb.TickLength = 0;

% ax4=nexttile(5,[1 2]);
% time_2023 = 1:16;
% plot(time_2023,cti(end-15:end).*0,'--k');hold on;
% plot(time_2023,cti(end-15:end),'color',[0.9 0.5 0.5],'LineWidth',3); 
% plot(time_2023,pmm(end-15:end),'color',[0.5 0.8 0.5],'LineWidth',3);
% plot(time_2023,coj(end-15:end),'color',[0.5 0.5 0.7],'LineWidth',3);
% plot(time_2023,cti(end-15:end).*0+0.5,'--r');hold on; grid off;
% patch('Faces',[1 2 3 4],'Vertices',[11 -1.5; 15 -1.5; 15 3.5; 11 3.5],...
%     'FaceColor',[ 86/255 86/255 86/255],'Facealpha',0.1,'EdgeColor','none')
% lg=legend('','nino3.4','PMM','NPMHW','','','','','Location','southeast');
% lg.Box='off'; lg.FontSize=14; lg.NumColumns=4;
% set(gca,'XTick',1:16); xlim([9 16]); ylim([-1.5 3.5]);
% set(gca,'XTickLabels',{'Jan^{ }','','','Apr^{ }','','','Jul^{ }','','','Oct^{ }','','','Jan^{+1}','','','Apr^{+1}'},'FontSize',12);
% set(gca,'XTickLabelRotation',0);
% ylabel('std')
% my_subtitle("e) Indices",18,9,3.5);

nexttile(5);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_pmm_djf,0.525,21,0);
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_pmm_djf);
hold on;setmycontourfdetails_us(1);grid off; 
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);
my_subtitle("e) Precip. comp. PMM",20,225,55);
cb = colorbar('southoutside'); cb.TickLength = 0;

nexttile(6);
my_contourf_land(lon_cpc,lat_cpc,prec_comp_mhw_djf,0.525,21,0);
% idx_lon = lon_cpc>275; idx_lon(lon_cpc>280) = 1;
% idx_lat = lat_cpc>33;  idx_lat(lon_cpc>40)  = 1;
% prec_ci_mhw_djf(idx_lon,idx_lat)=1;
my_overlap_95thdots_land(lon_cpc,lat_cpc,prec_ci_mhw_djf);
hold on;setmycontourfdetails_us(1);grid off; 
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);
my_subtitle("f) Precip. comp. MHW",20,225,55);
cb = colorbar('southoutside'); cb.TickLength = 0;

setMyColormap('MPL_BrBG',21); 
% setMyColormap('MPL_Greys',10,ax1); 
setMyColormap('cmocean_balance',21,ax2);

%% add  prec_key_regions
function add_prec_key_region(lon_ens,lat_ens,prec_box)
% plot([235 250 250 235 235], [40 40 48 48 40], 'k-', 'LineWidth', 2);
% plot([238 255 255 238 238], [39 39 25 25 39], 'k-', 'LineWidth', 2);
% plot([255 278 288 268 255], [31 31 40 40 31], 'k-', 'LineWidth', 2);
% plot([260 268 283 275 260], [31 31 40 40 31], 'k-', 'LineWidth', 2);

for k=1:size(prec_box,3)
    contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=[0 0 0]);
%     % if mod(k,2)==1
%     %     contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=[0 0 0]);
%     %     contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([100 140 200]./255));
%     %     contour(lon_ens,lat_ens,prec_box(:,:,3)',LevelList=1,LineWidth=1.5,EdgeColor=([100 140 200]./255));
%     % else
%     %     contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([200 140 100]./255));
    % end
end
end

% for k=1:2
%     if mod(k,2)==1
%         % contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([100 140 200]./255));
%         scatter(lon_ens(nlon1(k)),lat_ens(nlat1(k)),240,'o',...
%             'MarkerFaceColor','w','MarkerFaceAlpha',0.6,'MarkerEdgeColor',[0 0 0]./255,'LineWidth',1.5)
%         text(lon_ens(nlon1(k)),lat_ens(nlat1(k)),num2str(k),'FontSize',14,...
%             'color',[0 0 0]./255,'FontWeight','bold','HorizontalAlignment','center','VerticalAlignment','middle')
%     else
%         % contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([200 140 100]./255));
%         scatter(244,24,240,'o',...
%             'MarkerFaceColor','w','MarkerFaceAlpha',0.6,'MarkerEdgeColor',[0 0 0]./255,'LineWidth',1.5)
%         text(244,24,num2str(k),'FontSize',14,...
%             'color',[0 0 0]./255,'FontWeight','bold','HorizontalAlignment','center','VerticalAlignment','middle')
%     end
% end

function plottracks_2023(all_regional_results,regions, ...
    filtered_lons,filtered_lats,filtered_2023_lons,filtered_2023_lats)

% Define colors for different clusters and regions
% Define colors for region boundaries (3 regions only)
region_colors = [
    0.8 0.2 0.2;  % Red - Pacific Coast
    0.2 0.8 0.2;  % Green - Gulf of Mexico  
    0.2 0.2 0.8;  % Blue - Northeast US
];

% Generate cluster colors based on region colors (lighter/darker variations)
cluster_colors = [];
for region_idx = 1:3
    base_color = region_colors(region_idx, :);
    % Create variations: darker, base, lighter, very light
    cluster_colors = [cluster_colors; 
                     base_color * 0.5;           % Darker
                     base_color;                 % Base color
                     base_color * 0.7 + 0.3;     % Lighter
                     base_color * 0.4 + 0.6];    % Very light
end

% Define storm track pattern names for each region
pattern_names = {
    {'Pacific Storm', 'Alberta Clipper'};  % Region 1: Pacific Coast
    {'Gulf Coast Storm - Ocean Route', 'Gulf Coast Storm - Land Route'};  % Region 2: Gulf of Mexico
    {'East Coast Storm', 'Colorado Low'};  % Region 3: Northeast US
};

% Plot 2023 DJF tracks with corresponding cluster colors
tracks_plotted = false;
djf_2023_track_count = 0;
filtered_count  = 3174;
filtered_2023_count = 64;
num_regions    =3  ;
max_track_length = 20;

% Create a mapping from original storm indices to regional clusters
storm_to_region_cluster = containers.Map('KeyType', 'int32', 'ValueType', 'any');

for region_idx = 1:num_regions
    if ~all_regional_results(region_idx).valid
        continue;
    end
    
    results = all_regional_results(region_idx);
    
    % Map each storm to its cluster
    for i = 1:length(results.valid_indices)
        storm_idx = results.valid_indices(i);
        cluster_assignment = results.cluster_idx(i);
        
        % Store region and cluster info
        storm_to_region_cluster(storm_idx) = [region_idx, cluster_assignment];
    end
end

% Store handles for combined legend
combined_legend_handles = [];
combined_legend_labels = {};

for i = 1:filtered_2023_count
    % Get the filtered 2023 DJF track
    track_2023_lon = filtered_2023_lons{i};
    track_2023_lat = filtered_2023_lats{i};
    
    % Find the corresponding track in the main filtered dataset
    % by comparing coordinates
    matching_track_idx = [];
    for j = 1:filtered_count
        if length(filtered_lons{j}) == length(track_2023_lon) && ...
           length(filtered_lats{j}) == length(track_2023_lat) && ...
           all(abs(filtered_lons{j} - track_2023_lon) < 0.01) && ...
           all(abs(filtered_lats{j} - track_2023_lat) < 0.01)
            matching_track_idx = j;
            break;
        end
    end
    
    % If we found a match and it has cluster assignment, plot it
    if ~isempty(matching_track_idx) && storm_to_region_cluster.isKey(matching_track_idx)
        region_cluster_info = storm_to_region_cluster(matching_track_idx);
        region_idx = region_cluster_info(1);
        cluster_num = region_cluster_info(2);
        
        % Calculate color index based on region and cluster
        color_idx = (region_idx - 1) * 4 + cluster_num;
        if color_idx > size(cluster_colors, 1)
            color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
        end
        
        % Plot the track with cluster color
        if track_2023_lon(1)>260 && track_2023_lon(1)<270 && track_2023_lat(1)<35 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 2;
            h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.3], 'LineWidth', 2.5);
        elseif track_2023_lon(1)>260 && track_2023_lon(1)<275 && track_2023_lat(1)>33 && track_2023_lat(1)<36 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 2;
            h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.3], 'LineWidth', 2.5);
        elseif track_2023_lon(1)>270  && track_2023_lat(1)<33 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 1;
            h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.3], 'LineWidth', 2.5);
        elseif track_2023_lon(1)<260 && track_2023_lat(1)>40 && region_idx == 3
            h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                'Color', [0.2 0.2 0.2 0.2], 'LineWidth', 1.5);
        else
            if cluster_num ==1
                h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                    'Color', [cluster_colors(color_idx, :) 0.3], 'LineWidth', 2.5);
            else
                h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
                'Color', [cluster_colors(color_idx, :) 0.3], 'LineWidth', 2.5);
            end                
        end
        hold on;
        
        djf_2023_track_count = djf_2023_track_count + 1;
        
        % Add to legend (only first track)
        if ~tracks_plotted
            combined_legend_handles(end+1) = h_track;
            combined_legend_labels{end+1} = '2023 DJF Tracks';
            tracks_plotted = true;
        end
    else
        % Plot unclassified tracks in black
        h_track = plot(track_2023_lon, track_2023_lat, '-', ...
             'Color', [0.2 0.2 0.2 0.2], 'LineWidth', 1.5);
        hold on;
        
        % Add to legend for unclassified (only first one)
        if djf_2023_track_count == 0 && ~tracks_plotted
            combined_legend_handles(end+1) = h_track;
            combined_legend_labels{end+1} = '2023 DJF Unclassified';
            tracks_plotted = true;
        end
    end
end

% If no 2023 DJF tracks were found, show a warning
if djf_2023_track_count == 0 && filtered_2023_count == 0
    text(262.5, 35, 'No 2023 DJF tracks found in North America region', ...
         'HorizontalAlignment', 'center', 'FontSize', 12, 'Color', 'red');
elseif djf_2023_track_count == 0
    text(262.5, 35, sprintf('%d 2023 DJF tracks found but none matched patterns', filtered_2023_count), ...
         'HorizontalAlignment', 'center', 'FontSize', 10, 'Color', 'orange');
end

fprintf('Plotted %d classified 2023 DJF tracks out of %d filtered\n', ...
        djf_2023_track_count, filtered_2023_count);

% Plot cluster centers (representative patterns)
for region_idx = 1:num_regions
    if ~all_regional_results(region_idx).valid
        continue;
    end
    
    results = all_regional_results(region_idx);
    
    % Plot cluster centers with region-based colors
    for cluster_num = 1:results.num_clusters
        % Calculate color index based on region and cluster
        color_idx = (region_idx - 1) * 4 + cluster_num;
        if color_idx > size(cluster_colors, 1)
            color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
        end
        
        center_coords = results.cluster_centers(cluster_num, :);
        center_lon = center_coords(1:max_track_length);
        center_lat = center_coords(max_track_length+1:end);
        
        h_cluster = plot(center_lon, center_lat, 'Color', cluster_colors(color_idx, :), ...
             'LineWidth', 6, 'LineStyle', '-', 'MarkerSize', 6);
        
        % % Add to combined legend with region and pattern name
        % combined_legend_handles(end+1) = h_cluster;
        % if cluster_num <= length(pattern_names{region_idx})
        %     combined_legend_labels{end+1} = sprintf('%s Pattern: %s', ...
        %         regions(region_idx).name, pattern_names{region_idx}{cluster_num});
        % else
        %     combined_legend_labels{end+1} = sprintf('%s: Pattern %d', ...
        %         regions(region_idx).name, cluster_num);
        % end
    end
end

setmycontourfdetails_us(1);

end


function plottracks_clm(all_regional_results)

tracks_plotted = false;
num_regions    =3  ;
max_track_length = 20;


% Define colors for different clusters and regions
% Define colors for region boundaries (3 regions only)
region_colors = [
    0.8 0.2 0.2;  % Red - Pacific Coast
    0.2 0.8 0.2;  % Green - Gulf of Mexico  
    0.2 0.2 0.8;  % Blue - Northeast US
];

% Generate cluster colors based on region colors (lighter/darker variations)
cluster_colors = [];
for region_idx = 1:3
    base_color = region_colors(region_idx, :);
    % Create variations: darker, base, lighter, very light
    cluster_colors = [cluster_colors; 
                     base_color * 0.5;           % Darker
                     base_color;                 % Base color
                     base_color * 0.7 + 0.3;     % Lighter
                     base_color * 0.4 + 0.6];    % Very light
end

% Plot cluster centers (representative patterns)
for region_idx = 1:num_regions
    if ~all_regional_results(region_idx).valid
        continue;
    end
    
    results = all_regional_results(region_idx);
    
    % Plot cluster centers with region-based colors
    for cluster_num = 1:results.num_clusters
        % Calculate color index based on region and cluster
        color_idx = (region_idx - 1) * 4 + cluster_num;
        if color_idx > size(cluster_colors, 1)
            color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
        end
        
        center_coords = results.cluster_centers(cluster_num, :);
        center_lon = center_coords(1:max_track_length);
        center_lat = center_coords(max_track_length+1:end);
        
        h_cluster = plot(center_lon, center_lat, 'Color', cluster_colors(color_idx, :), ...
             'LineWidth', 4, 'LineStyle', '-', 'MarkerSize', 4);
        
    end
end

end