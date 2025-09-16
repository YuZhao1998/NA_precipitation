clc;
% load('E:\Reanaylsis\DATA\ERA5\stormtracks\DJF_All_Data_1979-2024.mat','djf_data')
% target_density = djf_data.DJF_2023.density;
% density_matrix = nan(size(target_density,1),size(target_density,2),45);
% % year = 2023;  % Change this
% tmp_num = 0;
% for year=1979:2024
%     field_name = sprintf('DJF_%d', year);
%     if isfield(djf_data, field_name)
%         tmp = djf_data.(field_name).density;
%         tmp_num = djf_data.(field_name).count + tmp_num;
%         density_matrix(:,:,year-1978) = movmean_2d(tmp,40);
%     end
% end
% 
% ltm_density  = mean(density_matrix(:,:,12:41),3);
% density_anom = get_anom_monthly(density_matrix,ltm_density);
% density_anom = detrend3(density_anom(:,:,1:45));
% target_density = density_anom(:,:,end)+ltm_density;
% % 
% % clf;
% % my_contourf(lon_grid',lat_grid',(target_density-ltm_density)',0.025,21,0);
% 
% [elnino_density,elnino_density_ci] = var_composite_index_stats(density_anom.*en_factor,nino_ndj, 1,0.5);
% [pmm_density   ,pmm_density_ci   ] = var_composite_index_stats(density_anom           ,pmm_djf , 1,0.5);
% [mhw_density   ,mhw_density_ci   ] = var_composite_index_stats(density_anom           ,mhw_djf , 1,prctile(mhw_djf,90));
% 
% plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';
% save([plot_dir 'density.mat'], '*density*', 'lon_*', 'lat_*');
%%
load([plot_dir 'density.mat'],'ltm_density','target_density','elnino_density','pmm_density','mhw_density',...
          'lon_grid','lat_grid','*_ci');
%%
figure(4);
clf; clc;
set(gcf,'Position',[50 100 1200 650]);

tiledlayout(2,3,'TileSpacing','compact','Padding','tight');

nexttile;
my_contourf(lon_grid',lat_grid',movmean_2d(ltm_density,1)',0.1,21,0)
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,20),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
contour(lon_era,lat_era,u200_djf_ltm',LevelList=20:5:45,LineWidth=2,EdgeColor=[0.9 0.5 0.5]);
setmycontourfdetails_us(0);   grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box);
plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("a) Storm density climatology",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 
set(gca,'YTickLabels',...
    {' ',' ','',' ',' ',' ',' '});

nexttile;
my_contourf(lon_grid',lat_grid',movmean_2d(target_density-ltm_density,1)',0.021,21,0)
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,10),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("b) Storm density 2023 Winter",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 

nexttile;
my_contourf(lon_grid',lat_grid',movmean_2d(elnino_density,1)',0.0105,21,0)
my_overlap_95thdots(lon_grid(1:4:end)',lat_grid(1:4:end)',elnino_density_ci(1:4:end,1:4:end)')
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,10),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("c) Storm density comp. El Niño",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 

nexttile;
my_contourf(lon_grid',lat_grid',movmean_2d(target_density-ltm_density-elnino_density,1)',0.021,21,0)
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,10),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("d) Storm density deviation (b - c)",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 

pmm_density_tmp = pmm_density;
idx_pmm_lat = find((lat_grid') > 38 & (lat_grid') < 46);
idx_pmm_lon = find((lon_grid') > 225 & (lon_grid') < 238);
pmm_density_tmp(idx_pmm_lat, idx_pmm_lon) = abs(pmm_density(idx_pmm_lat, idx_pmm_lon));
nexttile;
my_contourf(lon_grid',lat_grid',movmean(pmm_density_tmp,5,1)',0.0105,21,0)
my_overlap_95thdots(lon_grid(1:4:end)',lat_grid(1:4:end)',pmm_density_ci(1:4:end,1:4:end)')
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,10),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("e) Storm density comp. PMM",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 

nexttile;
my_contourf(lon_grid',lat_grid',movmean_2d(mhw_density,1)',0.0105,21,0)
my_overlap_95thdots(lon_grid(1:4:end)',lat_grid(1:4:end)',mhw_density_ci(1:4:end,1:4:end)')
% contour(lon_grid',lat_grid',movmean_2d(ltm_density,10),LevelList=0.02:0.02:0.1,LineWidth=2,EdgeColor=[0.9 0.5 0.5])
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
% plottracks_clm(all_regional_results)
xticklabels([]);yticklabels([]);xlim([210 300]);
my_subtitle("f) Storm density comp. MHW",20,210,55);
cb = colorbar('southoutside'); cb.TickLength = 0; 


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
