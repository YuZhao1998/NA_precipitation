%%
era5_dir = 'E:\Reanaylsis\DATA\ERA5\pre_processing_prec_data\';
plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';

load([era5_dir 'prec_djf_anom.mat']);
load([era5_dir 'z200_djf_anom.mat']);
load([era5_dir 'u200_djf_anom.mat']);
load([era5_dir 'eke200_djf_anom.mat']);
load([era5_dir 'ivt_djf_anom.mat']);

load([plot_dir 'data_2023.mat']);
load([plot_dir 'composites.mat']);
load([plot_dir 'confidence.mat']);
load([plot_dir 'climatology.mat']);
load([plot_dir 'utils.mat']);
% %%
% [z200_comp,z200_ci] = var_muti_reg_index_stats(z200_djf_anom, [pmm_djf,mhw_djf]);
% 
% % z200_comp_cti_djf = z200_comp(:,:,1).*en_factor;
% z200_comp_pmm_djf = z200_comp(:,:,1);
% z200_comp_mhw_djf = z200_comp(:,:,2);
% 
% % z200_ci_cti_djf = z200_ci(:,:,1);
% z200_ci_pmm_djf = z200_ci(:,:,1);
% z200_ci_mhw_djf = z200_ci(:,:,1);
%%
figure(3); clf; clc;
set(gcf,'Position',[50 100 1000 1000]);
tiledlayout(5,2,'TileSpacing','tight','Padding','tight');

% Z200
g = 9.8;
ax06 = nexttile(1);
my_contourf(lon_era,lat_era,z200_djf_23win./g,105,21);
xlim([160 300]); ylim([15 60]); grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% contour(lon_era,lat_era,(z200_djf_23win+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
my_subtitle("a) Z200 in 2023 Winter",20,160,60);
xticklabels([]);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax06 = nexttile(2);
my_contourf(lon_era,lat_era,u200_djf_23win,12,21);
xlim([160 300]); ylim([15 60]); grid off;
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
% contour(lon_era,lat_era,(u200_djf_23win+u200_djf_ltm)',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.5 0.9 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
my_subtitle("f) U200 in 2023 Winter",20,160,60);
xticklabels([]);yticklabels([]);
cb = colorbar('eastoutside'); cb.TickLength = 0; 


ax07 = nexttile(3);
my_contourf(lon_era,lat_era,z200_comp_cti_djf./g,105,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),z200_ci_cti_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
% contour(lon_era,lat_era,(z200_comp_cti_djf+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
my_subtitle("b) Z200 comp. El Niño",20,160,60);
xticklabels([]);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax07 = nexttile(4);
my_contourf(lon_era,lat_era,u200_comp_cti_djf,12,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),u200_ci_cti_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
% contour(lon_era,lat_era,(u200_comp_cti_djf+u200_djf_ltm)',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.5 0.9 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]);
my_subtitle("g) U200 comp. El Niño",20,160,60);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax08 = nexttile(5);
my_contourf(lon_era,lat_era,(z200_djf_23win-z200_comp_cti_djf)./g,105,21);
xlim([160 300]); ylim([15 60]); grid off;
% contour(lon_era,lat_era,(z200_djf_23win-z200_comp_cti_djf+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
my_subtitle("c) Z200 deviation (a - b)",20,160,60);
xticklabels([]);
cb = colorbar('eastoutside'); cb.TickLength = 0; 


ax08 = nexttile(6);
my_contourf(lon_era,lat_era,(u200_djf_23win-u200_comp_cti_djf),12,21);
xlim([160 300]); ylim([15 60]); grid off;
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
my_subtitle("h) U200 dedeviation (f - g)",20,160,60);
% contour(lon_era,lat_era,(u200_djf_23win-u200_comp_cti_djf+u200_djf_ltm)',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.5 0.9 0.5]);
% cb = colorbar('eastoutside'); cb.TickLength = 0; 
xticklabels([]);yticklabels([]);
yticklabels([]);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax09 = nexttile(7);
my_contourf(lon_era,lat_era,z200_comp_pmm_djf./g,52.5,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),z200_ci_pmm_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
% contour(lon_era,lat_era,(z200_comp_pmm_djf+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);
my_subtitle("d) Z200 comp. PMM",20,160,60);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax09 = nexttile(8);
my_contourf(lon_era,lat_era,u200_comp_pmm_djf,6,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),u200_ci_pmm_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
% contour(lon_era,lat_era,(u200_comp_pmm_djf+u200_djf_ltm)',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.5 0.9 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]);
my_subtitle("i) U200 comp. PMM",20,160,60);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax10 = nexttile(9);
my_contourf(lon_era,lat_era,z200_comp_mhw_djf./g,52.5,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),z200_ci_mhw_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
% contour(lon_era,lat_era,(z200_comp_mhw_djf+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
% yticklabels([]);
my_subtitle("e) Z200 comp. MHW",20,160,60);
cb = colorbar('eastoutside'); cb.TickLength = 0; 

ax10 = nexttile(10);
my_contourf(lon_era,lat_era,u200_comp_mhw_djf,6,21);
my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),u200_ci_mhw_djf(1:4:end,1:4:end))
xlim([160 300]); ylim([15 60]); grid off;
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
% contour(lon_era,lat_era,(u200_comp_mhw_djf+u200_djf_ltm)',LevelList=20:5:40,LineWidth=2,EdgeColor=[0.5 0.9 0.5]);
add_prec_key_region(lon_ens,lat_ens,prec_box);
yticklabels([]);
my_subtitle("j) U200 comp. MHW",20,160,60);
cb = colorbar('eastoutside'); cb.TickLength = 0; 
% ax10 = nexttile(5,[1 2]);
% my_contourf(lon_era,lat_era,(z200_comp_mhw_djf+z200_comp_pmm_djf)./g,52.5,21);
% % my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),z200_ci_mhw_djf(1:4:end,1:4:end))
% xlim([160 300]); ylim([15 60]); grid off;
% % contour(lon_era,lat_era,(z200_comp_mhw_djf+z200_djf_ltm)'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.9 0.5]);
% % contour(lon_era,lat_era,z200_djf_ltm'./g,LevelList=1.14e4:2e2:1.2e4,LineWidth=1,EdgeColor=[0.5 0.5 0.5]);
% add_prec_key_region(lon_ens,lat_ens,prec_box);
% yticklabels([]);
% my_subtitle("e) Z200 comp. PMM + MHW",20,160,60);
% cb = colorbar('eastoutside'); cb.TickLength = 0; 


setMyColormap('cmocean_balance',21);

% ax18 = nexttile(11);
% contourf(lon_era,lat_era,-(movmean_2d(ivt_djf_23win-ivt_comp_cti_djf,10))', ...
%         LevelList=-2.1e-4:0.5e-5:2.1e-4,LineStyle='none');clim([-.2e-4 .2e-4]);
% hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_cti_djf(1:4:end,1:4:end))
% quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_djf_23win(1:10:end,1:10:end)-uq_comp_cti_djf(1:10:end,1:10:end),10)', ...
%        movmean_2d(uq_djf_23win(1:10:end,1:10:end)-vq_comp_cti_djf(1:10:end,1:10:end),10)',5,'k')
% setmycontourfdetails_us(0);   
% xlim([220 260]); grid off;
% xticklabels([]);yticklabels([]);
% add_prec_key_region(lon_ens,lat_ens,prec_box);
% my_subtitle("f) IVT dev",20,220,55);
% cb = colorbar('eastoutside'); cb.TickLength = 0; 
% 
% ax19 = nexttile(12);
% contourf(lon_era,lat_era,-movmean_2d(ivt_comp_pmm_djf,10)', ...
%         LevelList=-1.05e-4:0.2e-5:1.05e-4,LineStyle='none');clim([-.08e-4 0.06e-4]);
% hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_pmm_djf(1:4:end,1:4:end))
% quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_comp_pmm_djf(1:10:end,1:10:end),10)', ...
%     movmean_2d(vq_comp_pmm_djf(1:10:end,1:10:end),10)',5,'k')
% setmycontourfdetails_us(0);   
% xlim([220 260]); grid off;
% xticklabels([]);yticklabels([]);
% add_prec_key_region(lon_ens,lat_ens,prec_box);
% my_subtitle("g) IVT comp. PMM",20,220,55);
% cb = colorbar('eastoutside'); cb.TickLength = 0; 

% setMyColormap('MPL_BrBG',21,ax18); 
% setMyColormap('MPL_BrBG',21,ax19); 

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

function plottracks_clm(all_regional_results,regions)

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