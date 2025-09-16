% % Simple script to plot existing storm track data
% % Assumes you already have DJF_Storm_Tracks_1979_2024.mat
% %%
% % clear; clc; close all;
% base_path = 'E:\Reanaylsis\DATA\ERA5\stormtracks\';
% start_year = 1979;
% end_year = 2024;
% 
% DJF months
% djf_months = [12, 1, 2]; % December, January, February
% 
% Initialize storage for all storm tracks
% all_storm_lons = {};
% all_storm_lats = {};
% storm_count = 0;
% 
% % Loop through years and DJF months
% fprintf('Extracting storm tracks for DJF seasons from %d to %d...\n', start_year, end_year);
% 
% for year = start_year:end_year
%     for month_idx = 1:length(djf_months)
%         month = djf_months(month_idx);
% 
%         Handle December of previous year for DJF season
%         if month == 12
%             current_year = year;
%             if current_year < start_year
%                 continue; % Skip December before start_year
%             end
%         else
%             current_year = year + 1;
%             if current_year > end_year
%                 continue; % Skip months after end_year
%             end
%         end
% 
%         Construct directory path
%         month_dir = fullfile(base_path, sprintf('%d', current_year), sprintf('%02d', month));
% 
%         Check if directory exists
%         if ~exist(month_dir, 'dir')
%             fprintf('Warning: Directory does not exist: %s\n', month_dir);
%             continue;
%         end
% 
%         Get all CSV files in the directory
%         csv_files = dir(fullfile(month_dir, '*.csv'));
% 
%         if isempty(csv_files)
%             fprintf('Warning: No CSV files found in: %s\n', month_dir);
%             continue;
%         end
% 
%         fprintf('Processing %d/%02d: %d storm files\n', current_year, month, length(csv_files));
% 
%         Process each storm file
%         for file_idx = 1:length(csv_files)
%             file_path = fullfile(month_dir, csv_files(file_idx).name);
% 
%             try
%                 Read the CSV file
%                 storm_data = readtable(file_path);
% 
%                 Check if required columns exist
%                 if ~all(ismember({'lon', 'lat'}, storm_data.Properties.VariableNames))
%                     fprintf('Warning: Required columns (lon, lat) not found in: %s\n', file_path);
%                     continue;
%                 end
% 
%                 Extract longitude and latitude
%                 storm_lon = storm_data.lon;
%                 storm_lat = storm_data.lat;
% 
%                 Remove NaN values
%                 valid_idx = ~isnan(storm_lon) & ~isnan(storm_lat);
%                 storm_lon = storm_lon(valid_idx);
%                 storm_lat = storm_lat(valid_idx);
% 
%                 Skip if no valid data points
%                 if isempty(storm_lon)
%                     continue;
%                 end
% 
%                 Store the storm track
%                 storm_count = storm_count + 1;
%                 all_storm_lons{storm_count} = storm_lon;
%                 all_storm_lats{storm_count} = storm_lat;
% 
%             catch ME
%                 fprintf('Error reading file %s: %s\n', file_path, ME.message);
%                 continue;
%             end
%         end
%     end
% end
% 
% fprintf('Total storms extracted: %d\n', storm_count);

%% Load existing data
data_file = 'DJF_Storm_Tracks_1979_2024.mat';  % Adjust filename as needed

if exist(data_file, 'file')
    fprintf('Loading storm track data from: %s\n', data_file);
    load(data_file);
    fprintf('Loaded %d storm tracks\n', storm_count);
else
    fprintf('Error: Data file not found: %s\n', data_file);
    fprintf('Available .mat files:\n');
    dir('*.mat')
    return;
end

%% Quick data inspection
fprintf('\n=== Data Summary ===\n');
if storm_count > 0
    % Sample first storm
    sample_lon = all_storm_lons{1};
    sample_lat = all_storm_lats{1};

    fprintf('First storm: %d points\n', length(sample_lon));
    fprintf('Longitude range: %.2f to %.2f\n', min(sample_lon), max(sample_lon));
    fprintf('Latitude range: %.2f to %.2f\n', min(sample_lat), max(sample_lat));

    % The data is always in -180:180 format, needs conversion to 0:360
    fprintf('Longitude format: -180 to 180 (needs conversion to 0:360)\n');
else
    fprintf('No storms in data!\n');
    return;
end

%% Convert to 0:360 format (always needed)
fprintf('Converting longitude from -180:180 to 0:360 format...\n');
for i = 1:storm_count
    lon_data = all_storm_lons{i};
    % Convert negative longitudes: -180 to 0 becomes 180 to 360
    lon_data(lon_data < 0) = lon_data(lon_data < 0) + 360;
    all_storm_lons{i} = lon_data;
end

% Check conversion result
sample_lon_converted = all_storm_lons{1};
fprintf('After conversion - Longitude range: %.2f to %.2f\n', min(sample_lon_converted), max(sample_lon_converted));

%% Filter to North America region (225-300°E, 20-50°N)
fprintf('Filtering to North America region (225-300°E, 20-55°N)...\n');

filtered_lons = {};
filtered_lats = {};
filtered_count = 0;

for i = 1:storm_count
    storm_lon = all_storm_lons{i};
    storm_lat = all_storm_lats{i};

    % Check which points are in North America region
    in_region = storm_lon >= 225 & storm_lon <= 300 & storm_lat >= 20 & storm_lat <= 55;

    if any(in_region)
        % Keep points in region
        na_lon = storm_lon(in_region);
        na_lat = storm_lat(in_region);

        if length(na_lon) >= 2  % Need at least 2 points for a track
            filtered_count = filtered_count + 1;
            filtered_lons{filtered_count} = na_lon;
            filtered_lats{filtered_count} = na_lat;
        end
    end
end

fprintf('Filtered to %d storms in North America\n', filtered_count);

if filtered_count == 0
    fprintf('No storms found in North America region!\n');
    fprintf('Check your data coordinate system and regional bounds.\n');
    return;
end

% %% Plot the storm tracks
% fprintf('Plotting %d storm tracks...\n', filtered_count);
% 
% figure('Position', [100, 100, 1200, 800]);
% 
% % Plot all tracks
% for i = 1:filtered_count
%     plot(filtered_lons{i}, filtered_lats{i}, 'b-', 'LineWidth', 0.5, 'Color', [0.2 0.2 0.8 0.3]);
%     hold on;
% 
%     % Progress indicator
%     if mod(i, 500) == 0
%         fprintf('Plotted %d/%d tracks\n', i, filtered_count);
%     end
% end
% 
% % Add your coastline function
% setmycontourfdetails_us;
% 
% title(sprintf('DJF Storm Tracks (%d-%d) - %d tracks', start_year, end_year, filtered_count), ...
%       'FontSize', 14, 'FontWeight', 'bold');
% 
% % Save plot
% save_name = sprintf('DJF_Storm_Tracks_%d_%d.png', start_year, end_year);
% saveas(gcf, save_name, 'png');
% fprintf('Plot saved as: %s\n', save_name);
% 
% %% Create density plot
% figure('Position', [150, 150, 1200, 800]);
% 
% % Create density grid
% lon_bins = 225:2:300;
% lat_bins = 20:2:50;
% [lon_grid, lat_grid] = meshgrid(lon_bins, lat_bins);
% density_grid = zeros(size(lon_grid));
% 
% % Calculate density
% fprintf('Calculating storm track density...\n');
% for i = 1:filtered_count
%     for j = 1:length(filtered_lons{i})
%         lon_idx = find(lon_bins <= filtered_lons{i}(j), 1, 'last');
%         lat_idx = find(lat_bins <= filtered_lats{i}(j), 1, 'last');
% 
%         if ~isempty(lon_idx) && ~isempty(lat_idx) && ...
%            lon_idx <= length(lon_bins) && lat_idx <= length(lat_bins)
%             density_grid(lat_idx, lon_idx) = density_grid(lat_idx, lon_idx) + 1;
%         end
%     end
% end
% 
% % Plot density
% pcolor(lon_grid, lat_grid, density_grid);
% shading interp;
% colorbar;
% 
% % Add coastlines
% setmycontourfdetails_us;
% 
% title(sprintf('DJF Storm Track Density (%d-%d)', start_year, end_year), ...
%       'FontSize', 14, 'FontWeight', 'bold');
% 
% % Save density plot
% density_name = sprintf('DJF_Storm_Density_%d_%d.png', start_year, end_year);
% saveas(gcf, density_name, 'png');
% fprintf('Density plot saved as: %s\n', density_name);
% 
% fprintf('\nPlotting complete!\n');

%% K-means clustering for multiple regions
fprintf('\n=== Multi-Region K-means Clustering Analysis ===\n');

% Define all seed regions
regions = struct();

% Pacific Coast entry region
regions(1).name = 'a) Pacific Coast';
regions(1).lon_min = 230; % ~140°W
regions(1).lon_max = 241; % ~115°W
regions(1).lat_min = 23;  % 35°N
regions(1).lat_max = 49;  % 50°N

% Gulf of Mexico region
regions(2).name = 'b) Gulf of Mexico';
regions(2).lon_min = 263; % ~95°W
regions(2).lon_max = 290; % ~75°W
regions(2).lat_min = 22;  % 25°N
regions(2).lat_max = 32;  % 35°N

% Great Lakes region
regions(3).name = 'c) Central-Eastern U.S.';
regions(3).lon_min = 255; % ~85°W
regions(3).lon_max = 295; % ~65°W
regions(3).lat_min = 35;  % 40°N
regions(3).lat_max = 42;  % 50°N

% % Central Plains region
% regions(4).name = 'Central Plains';
% regions(4).lon_min = 255; % ~105°W
% regions(4).lon_max = 275; % ~85°W
% regions(4).lat_min = 35;  % 30°N
% regions(4).lat_max = 45;  % 45°N
% 
% % Northeast Coast region
% regions(5).name = 'Northeast Coast';
% regions(5).lon_min = 285; % ~75°W
% regions(5).lon_max = 305; % ~55°W
% regions(5).lat_min = 35;  % 35°N
% regions(5).lat_max = 48;  % 48°N

num_regions = length(regions);

% Parameters for clustering
max_track_length = 20;
num_clusters_per_region = 2;  % Number of clusters per region

load('D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\storms_kmeans.mat')
% % Storage for all regional results
% all_regional_results = struct();
% 
% % Process each region
% for region_idx = 1:num_regions
%     current_region = regions(region_idx);
% 
%     fprintf('\nProcessing %s region...\n', current_region.name);
%     fprintf('Region bounds: %.0f-%.0f°E, %.0f-%.0f°N\n', ...
%             current_region.lon_min, current_region.lon_max, ...
%             current_region.lat_min, current_region.lat_max);
% 
%     % Filter storms that pass through this region
%     region_track_indices = [];
% 
%     for i = 1:filtered_count
%         track_lon = filtered_lons{i};
%         track_lat = filtered_lats{i};
% 
%         % Check if any part of the track passes through the region
%         in_region = track_lon >= current_region.lon_min & track_lon <= current_region.lon_max & ...
%                    track_lat >= current_region.lat_min & track_lat <= current_region.lat_max;
% 
%         if any(in_region)
%             region_track_indices = [region_track_indices; i];
%         end
%     end
% 
%     fprintf('Found %d storms in %s\n', length(region_track_indices), current_region.name);
% 
%     if length(region_track_indices) < 5
%         fprintf('Warning: Too few storms in %s for clustering\n', current_region.name);
%         all_regional_results(region_idx).valid = false;
%         continue;
%     end
% 
%     % Prepare tracks for clustering
%     standardized_tracks = [];
%     valid_indices = [];
% 
%     for i = 1:length(region_track_indices)
%         track_idx = region_track_indices(i);
%         track_lon = filtered_lons{track_idx};
%         track_lat = filtered_lats{track_idx};
% 
%         if length(track_lon) < 3
%             continue;
%         end
% 
%         % Interpolate to standard length
%         track_points = 1:length(track_lon);
%         standard_points = linspace(1, length(track_lon), max_track_length);
% 
%         interp_lon = interp1(track_points, track_lon, standard_points, 'linear');
%         interp_lat = interp1(track_points, track_lat, standard_points, 'linear');
% 
%         feature_vector = [interp_lon, interp_lat];
% 
%         if ~any(isnan(feature_vector))
%             standardized_tracks = [standardized_tracks; feature_vector];
%             valid_indices = [valid_indices; track_idx];
%         end
%     end
% 
%     % Perform clustering
%     % if region_idx ~= 2
%     %     num_clusters_per_region = 1;
%     % end
%     actual_clusters = min(num_clusters_per_region, floor(length(valid_indices)/3));
% 
%     if actual_clusters >= 2
%         [cluster_idx, cluster_centers] = kmeans(standardized_tracks, actual_clusters, ...
%                                                'Replicates', 5, 'Display', 'off');
% 
%         % Store results
%         all_regional_results(region_idx).valid = true;
%         all_regional_results(region_idx).cluster_idx = cluster_idx;
%         all_regional_results(region_idx).cluster_centers = cluster_centers;
%         all_regional_results(region_idx).valid_indices = valid_indices;
%         all_regional_results(region_idx).num_clusters = actual_clusters;
%         all_regional_results(region_idx).region = current_region;
% 
%         fprintf('Completed clustering for %s: %d clusters\n', current_region.name, actual_clusters);
%     else
%         fprintf('Warning: Too few tracks for clustering in %s\n', current_region.name);
%         all_regional_results(region_idx).valid = false;
%     end
% end
% 
% %% Analyze similarity between regional patterns and merge if needed
% fprintf('\n=== Pattern Similarity Analysis ===\n');
% 
% % Calculate similarity between cluster centers from different regions
% similarity_threshold = 0.9;  % Adjust this threshold (0-1, higher = more similar required)
% 
% % Get all valid cluster centers
% all_centers = [];
% center_regions = [];
% center_info = [];
% 
% for region_idx = 1:num_regions
%     if all_regional_results(region_idx).valid
%         results = all_regional_results(region_idx);
% 
%         for cluster_num = 1:results.num_clusters
%             all_centers = [all_centers; results.cluster_centers(cluster_num, :)];
%             center_regions = [center_regions; region_idx];
%             center_info = [center_info; [region_idx, cluster_num]];
%         end
%     end
% end
% 
% if size(all_centers, 1) > 1
%     % Calculate correlation matrix between all cluster centers
%     similarity_matrix = corrcoef(all_centers');
% 
%     % Find similar patterns (excluding self-correlation)
%     [row, col] = find(triu(similarity_matrix, 1) > similarity_threshold);
% 
%     if ~isempty(row)
%         fprintf('Found %d pairs of similar patterns:\n', length(row));
% 
%         merge_groups = [];
% 
%         for i = 1:length(row)
%             center1_idx = row(i);
%             center2_idx = col(i);
% 
%             region1 = center_regions(center1_idx);
%             region2 = center_regions(center2_idx);
% 
%             cluster1 = center_info(center1_idx, 2);
%             cluster2 = center_info(center2_idx, 2);
% 
%             similarity = similarity_matrix(center1_idx, center2_idx);
% 
%             fprintf('  %s (Cluster %d) <-> %s (Cluster %d): %.3f similarity\n', ...
%                     regions(region1).name, cluster1, regions(region2).name, cluster2, similarity);
% 
%             % Store merge information
%             merge_groups = [merge_groups; region1, cluster1, region2, cluster2, similarity];
%         end
% 
%         % Create merged region analysis
%         fprintf('\n=== Creating Merged Analysis ===\n');
% 
%         % Group similar regions together
%         unique_regions = unique([merge_groups(:,1); merge_groups(:,3)]);
%         merged_regions = struct();
%         merged_count = 0;
% 
%         processed_regions = [];
% 
%         for i = 1:length(unique_regions)
%             region_idx = unique_regions(i);
% 
%             if ismember(region_idx, processed_regions)
%                 continue;
%             end
% 
%             % Find all regions similar to this one
%             similar_to_this = merge_groups(merge_groups(:,1) == region_idx | merge_groups(:,3) == region_idx, :);
%             all_similar_regions = unique([similar_to_this(:,1); similar_to_this(:,3)]);
% 
%             merged_count = merged_count + 1;
% 
%             if length(all_similar_regions) > 1
%                 % Create merged region name
%                 region_names = {};
%                 for j = 1:length(all_similar_regions)
%                     region_names{j} = regions(all_similar_regions(j)).name;
%                 end
%                 merged_regions(merged_count).name = strjoin(region_names, ' + ');
%                 merged_regions(merged_count).component_regions = all_similar_regions;
% 
%                 fprintf('Merged region %d: %s\n', merged_count, merged_regions(merged_count).name);
% 
%                 processed_regions = [processed_regions; all_similar_regions];
%             else
%                 % Single region (no merging needed)
%                 merged_regions(merged_count).name = regions(region_idx).name;
%                 merged_regions(merged_count).component_regions = region_idx;
% 
%                 processed_regions = [processed_regions; region_idx];
%             end
%         end
% 
%         % Add regions that weren't part of any merging
%         for region_idx = 1:num_regions
%             if all_regional_results(region_idx).valid && ~ismember(region_idx, processed_regions)
%                 merged_count = merged_count + 1;
%                 merged_regions(merged_count).name = regions(region_idx).name;
%                 merged_regions(merged_count).component_regions = region_idx;
%             end
%         end
% 
%     else
%         fprintf('No similar patterns found (threshold = %.2f)\n', similarity_threshold);
% 
%         % No merging needed - use original regions
%         merged_regions = struct();
%         merged_count = 0;
% 
%         for region_idx = 1:num_regions
%             if all_regional_results(region_idx).valid
%                 merged_count = merged_count + 1;
%                 merged_regions(merged_count).name = regions(region_idx).name;
%                 merged_regions(merged_count).component_regions = region_idx;
%             end
%         end
%     end
% else
%     fprintf('Insufficient data for similarity analysis\n');
% 
%     % Use original regions
%     merged_regions = struct();
%     merged_count = 0;
% 
%     for region_idx = 1:num_regions
%         if all_regional_results(region_idx).valid
%             merged_count = merged_count + 1;
%             merged_regions(merged_count).name = regions(region_idx).name;
%             merged_regions(merged_count).component_regions = region_idx;
%         end
%     end
% end
% 
% %% Create merged analysis and recompute clusters
% fprintf('\n=== Recomputing Clusters for Merged Regions ===\n');
% 
% merged_results = struct();
% 
% for merged_idx = 1:merged_count
%     current_merged = merged_regions(merged_idx);
% 
%     fprintf('Processing merged region: %s\n', current_merged.name);
% 
%     % Combine all tracks from component regions
%     combined_track_indices = [];
% 
%     for comp_idx = 1:length(current_merged.component_regions)
%         region_idx = current_merged.component_regions(comp_idx);
% 
%         if all_regional_results(region_idx).valid
%             combined_track_indices = [combined_track_indices; all_regional_results(region_idx).valid_indices];
%         end
%     end
% 
%     % Remove duplicates
%     combined_track_indices = unique(combined_track_indices);
% 
%     fprintf('  Combined tracks: %d\n', length(combined_track_indices));
% 
%     if length(combined_track_indices) < 5
%         merged_results(merged_idx).valid = false;
%         continue;
%     end
% 
%     % Prepare tracks for clustering
%     standardized_tracks = [];
%     valid_indices = [];
% 
%     for i = 1:length(combined_track_indices)
%         track_idx = combined_track_indices(i);
%         track_lon = filtered_lons{track_idx};
%         track_lat = filtered_lats{track_idx};
% 
%         if length(track_lon) < 3
%             continue;
%         end
% 
%         % Interpolate to standard length
%         track_points = 1:length(track_lon);
%         standard_points = linspace(1, length(track_lon), max_track_length);
% 
%         interp_lon = interp1(track_points, track_lon, standard_points, 'linear');
%         interp_lat = interp1(track_points, track_lat, standard_points, 'linear');
% 
%         feature_vector = [interp_lon, interp_lat];
% 
%         if ~any(isnan(feature_vector))
%             standardized_tracks = [standardized_tracks; feature_vector];
%             valid_indices = [valid_indices; track_idx];
%         end
%     end
% 
%     % Perform clustering on merged data
%     actual_clusters = min(4, floor(length(valid_indices)/5));  % Up to 4 clusters per merged region
% 
%     if actual_clusters >= 2
%         [cluster_idx, cluster_centers] = kmeans(standardized_tracks, actual_clusters, ...
%                                                'Replicates', 5, 'Display', 'off');
% 
%         % Store merged results
%         merged_results(merged_idx).valid = true;
%         merged_results(merged_idx).cluster_idx = cluster_idx;
%         merged_results(merged_idx).cluster_centers = cluster_centers;
%         merged_results(merged_idx).valid_indices = valid_indices;
%         merged_results(merged_idx).num_clusters = actual_clusters;
%         merged_results(merged_idx).merged_region = current_merged;
% 
%         fprintf('  Completed clustering: %d clusters\n', actual_clusters);
%     else
%         merged_results(merged_idx).valid = false;
%         fprintf('  Insufficient tracks for clustering\n');
%     end
% end
%%
figure(2);
set(gcf,'Position',[50 100 1200 750]);
clf; tiledlayout(3,3,'TileSpacing','compact','Padding','tight');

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
                     base_color * 0.3;           % Darker
                     base_color;                 % Base color
                     base_color * 0.7 + 0.3;     % Very Light
                     base_color * 0.4 + 0.6];    % Very light
end

% Define storm track pattern names for each region
pattern_names = {
    {'Pacific Coast - Subtropical  ', 'Pacific Coast - Polar  '};  % Region 1: Pacific Coast
    {'Gulf Coast  - Ocean Route  ', 'Gulf Coast  - Land Route  '};  % Region 2: Gulf of Mexico
    {'East Coast  ', 'Colorado Low  '};  % Region 3: Northeast US
};
nexttile_title_num = ['a) ';'b) ' ;'c) '];

for region_idx = 1:num_regions
    nexttile(region_idx*3-2);
    
    if ~all_regional_results(region_idx).valid
        text(262.5, 35, sprintf('Insufficient data\nfor %s', regions(region_idx).name), ...
             'HorizontalAlignment', 'center', 'FontSize', 10);
        title(sprintf('%s (No data)', regions(region_idx).name), 'FontSize', 12);
        setmycontourfdetails_us;
        continue;
    end
    
    results = all_regional_results(region_idx);
    current_region = results.region;
    
    % Store handles for legend
    legend_handles = [];
    legend_labels = {};
    
    % Plot tracks by cluster with different line styles and colors
    for cluster_num = 1:results.num_clusters
        % Calculate color index based on region and cluster
        color_idx = (region_idx - 1) * 4 + cluster_num;
        if color_idx > size(cluster_colors, 1)
            color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
        end
        
        % Determine line style based on cluster number
        if cluster_num == 1
            line_style = '-';   % Solid line for cluster 1
        else
            line_style = '-.';  % Dash-dot line for cluster 2
        end
        
        % Get indices of tracks belonging to this cluster
        cluster_track_indices = find(results.cluster_idx == cluster_num);
        
        % Plot all tracks in this cluster
        cluster_plotted = false;
        for i = 1:length(cluster_track_indices)
            track_idx = results.valid_indices(cluster_track_indices(i));
            h_track = plot(filtered_lons{track_idx}, filtered_lats{track_idx}, line_style, ...
                 'Color', [cluster_colors(color_idx, :) 0.2], 'LineWidth', 0.5);
            hold on;
            
            % % Only add one track per cluster to legend
            % if ~cluster_plotted
            %     legend_handles(end+1) = h_track;
            %     if cluster_num <= length(pattern_names{region_idx})
            %         legend_labels{end+1} = pattern_names{region_idx}{cluster_num};
            %     else
            %         legend_labels{end+1} = sprintf('Pattern %d', cluster_num);
            %     end
            %     cluster_plotted = true;
            % end
        end
    end

    setmycontourfdetails_us(1);
    set(gca,'TickDir','out')
    
    % Plot cluster centers with thick lines
    for cluster_num = 1:results.num_clusters
        % Calculate color index based on region and cluster
        color_idx = (region_idx - 1) * 4 + cluster_num;
        if color_idx > size(cluster_colors, 1)
            color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
        end
        
        % Determine line style based on cluster number
        if cluster_num == 1
            line_style = '-';   % Solid line for cluster 1
        else
            line_style = '-.';  % Dash-dot line for cluster 2
        end
        
        center_coords = results.cluster_centers(cluster_num, :);
        center_lon = center_coords(1:max_track_length);
        center_lat = center_coords(max_track_length+1:end);
        
        h_cluster = plot(center_lon, center_lat, '-', ...
             'Color', cluster_colors(color_idx, :), 'LineWidth', 5);
    end
    
    % Draw region boundaries with region-specific colors
    current_region = results.region;
    h_boundary = rectangle('Position', [current_region.lon_min, current_region.lat_min, ...
                          current_region.lon_max - current_region.lon_min, ...
                          current_region.lat_max - current_region.lat_min], ...
             'EdgeColor', region_colors(region_idx,:), 'LineWidth', 2, 'LineStyle', '--');
    
    my_subtitle(sprintf('%s %s', nexttile_title_num(region_idx,:),current_region.name), ...
                  18,225,55);
       
    xticklabels([]);yticklabels([]);
    ylim([20 55]); xlim([225 300])
    grid off;
    
end


% %%
% % Plot individual regions (3 subplots)
% 
% for region_idx = 1:num_regions
%     nexttile(region_idx*3-2);
% 
%     if ~all_regional_results(region_idx).valid
%         text(262.5, 35, sprintf('Insufficient data\nfor %s', regions(region_idx).name), ...
%              'HorizontalAlignment', 'center', 'FontSize', 10);
%         title(sprintf('%s (No data)', regions(region_idx).name), 'FontSize', 12);
%         setmycontourfdetails_us;
%         continue;
%     end
% 
%     results = all_regional_results(region_idx);
%     current_region = results.region;
% 
%     % Store handles for legend
%     legend_handles = [];
%     legend_labels = {};
% 
%     % Plot all tracks in light gray
%     for i = 1:length(results.valid_indices)
%         track_idx = results.valid_indices(i);
%         h_track = plot(filtered_lons{track_idx}, filtered_lats{track_idx}, '-', ...
%              'Color', [0.8 0.8 0.8], 'LineWidth', 0.3);
%         hold on;
%         if i == 1  % Only add one track handle to legend
%             legend_handles(end+1) = h_track;
%             legend_labels{end+1} = 'Individual Tracks';
%         end
%     end
% 
%     % Plot cluster centers with region-based colors
%     for cluster_num = 1:results.num_clusters
%         % Calculate color index based on region and cluster
%         color_idx = (region_idx - 1) * 4 + cluster_num;
%         if color_idx > size(cluster_colors, 1)
%             color_idx = mod(color_idx - 1, size(cluster_colors, 1)) + 1;
%         end
% 
%         center_coords = results.cluster_centers(cluster_num, :);
%         center_lon = center_coords(1:max_track_length);
%         center_lat = center_coords(max_track_length+1:end);
% 
%         h_cluster = plot(center_lon, center_lat, 'Color', cluster_colors(color_idx, :), ...
%              'LineWidth', 5);
% 
%         % Add to legend with pattern name
%         legend_handles(end+1) = h_cluster;
%         if cluster_num <= length(pattern_names{region_idx})
%             legend_labels{end+1} = pattern_names{region_idx}{cluster_num};
%         else
%             legend_labels{end+1} = sprintf('Pattern %d', cluster_num);
%         end
%     end
% 
%     % Draw region boundaries with region-specific colors
%     current_region = results.region;
%     h_boundary = rectangle('Position', [current_region.lon_min, current_region.lat_min, ...
%                           current_region.lon_max - current_region.lon_min, ...
%                           current_region.lat_max - current_region.lat_min], ...
%              'EdgeColor', region_colors(region_idx,:), 'LineWidth', 2, 'LineStyle', '--');
% 
%     % Add boundary to legend
%     % legend_handles(end+1) = h_boundary;
%     % legend_labels{end+1} = 'Region Boundary';
% 
%     my_subtitle(sprintf('%s %s', nexttile_title_num(region_idx,:),current_region.name), ...
%                   18,225,55);
%     % my_subtitle(sprintf('%s (%d tracks)', current_region.name, ...
%     %               length(results.valid_indices)),16,225,55);
%     % title(sprintf('%s (%d tracks, %d patterns)', current_region.name, ...
%     %               length(results.valid_indices), results.num_clusters), 'FontSize', 11);
% 
%     setmycontourfdetails_us(1);
%     xticklabels([]);yticklabels([]);
%     ylim([20 55]); xlim([225 300])
%     grid off;
% 
%     % Add legend to each subplot
%     % legend(legend_handles, legend_labels, 'Location', 'best', 'FontSize', 8);
% end

% Combined plot (4th subplot) - Modified to show 2023 DJF tracks with corresponding colors
nexttile(2,[2 2]);

prec_djf_2023_dev = prec_djf(:,:,end)-prec_comp_cti_djf;
prec_djf_2023_dev(:,lat_cpc>=50) = 0;
prec_djf_2023_dev(lon_cpc>270,lat_cpc>45) = 0;
prec_djf_2023_dev(lon_cpc>265,lat_cpc<30) = 0;
% 
prec_djf_2023_dev = movmean_2d(prec_djf_2023_dev,3);

my_contourf_land(lon_cpc,lat_cpc,prec_djf_2023_dev,0.9,9,0);
cb = colorbar('eastoutside'); cb.TickLength = 0; 
setMyColormap('MPL_BrBG',9);

% Mountain patches
% contourf(x(270:300),y(121:130),topo(121:130,270:300),  [500 500],'EdgeColor','k','FaceColor','k');
% contourf(x(240:265),y(121:140),topo(121:140,240:265),[2000 2000],'EdgeColor','k','FaceColor','k');

% Store handles for combined legend
combined_legend_handles = [];
combined_legend_labels = {};

% Identify 2023 DJF storms - they are the last 329 storms in the dataset
djf_2023_count = 329;
djf_2023_indices = (storm_count - djf_2023_count  + 1 ):storm_count ;

% Filter 2023 DJF storms to North America region (225-300°E, 20-55°N)
fprintf('Filtering 2023 DJF storms to North America region...\n');
filtered_2023_lons = {};
filtered_2023_lats = {};
filtered_2023_count = 0;
original_to_filtered_2023_map = []; % Maps original storm index to filtered index

for i = 1:length(djf_2023_indices)
    storm_idx = djf_2023_indices(i);
    storm_lon = all_storm_lons{storm_idx};
    storm_lat = all_storm_lats{storm_idx};
    
    % Check which points are in North America region
    in_region = storm_lon >= 225 & storm_lon <= 300 & storm_lat >= 20 & storm_lat <= 55;
    
    if any(in_region)
        % Keep points in region
        na_lon = storm_lon(in_region);
        na_lat = storm_lat(in_region);
        
        if length(na_lon) >= 2  % Need at least 2 points for a track
            filtered_2023_count = filtered_2023_count + 1;
            filtered_2023_lons{filtered_2023_count} = na_lon;
            filtered_2023_lats{filtered_2023_count} = na_lat;
            original_to_filtered_2023_map = [original_to_filtered_2023_map; storm_idx, filtered_2023_count];
        end
    end
end

fprintf('Filtered 2023 DJF storms: %d out of %d pass through North America\n', ...
        filtered_2023_count, djf_2023_count);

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

% Plot 2023 DJF tracks with corresponding cluster colors
tracks_plotted = false;
djf_2023_track_count = 0;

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
        if track_2023_lon(1)>260 && track_2023_lon(1)<270 && track_2023_lat(1)<30 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 1;
            h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.5], 'LineWidth', 2.5);
        elseif track_2023_lon(1)>260 && track_2023_lon(1)<275 && track_2023_lat(1)>31 && track_2023_lat(1)<36 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 2;
            h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.5], 'LineWidth', 2.5);
        elseif track_2023_lon(1)>270  && track_2023_lat(1)<33 && region_idx == 3
            tmp_color_idx = (2 - 1) * 4 + 1;
            h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                'Color', [cluster_colors(tmp_color_idx, :) 0.5], 'LineWidth', 2.5);
        % elseif track_2023_lat(1)<30 && region_idx == 2
        %     tmp_color_idx = (2 - 1) * 4 + 2;
        %     h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
        %         'Color', [cluster_colors(tmp_color_idx, :) 0.5], 'LineWidth', 2.5);
        % elseif track_2023_lon(1)<260 && track_2023_lat(1)>40 && region_idx == 3
        %     h_track = plot(track_2023_lon, track_2023_lat, '-', ...
        %      'Color', [0.2 0.2 0.2 0.2], 'LineWidth', 1.5);
        else
            if cluster_num == 1
                h_track = plot(track_2023_lon, track_2023_lat, '-', ...
                    'Color', [cluster_colors(color_idx, :) 0.5], 'LineWidth', 2.5);
            else
                h_track = plot(track_2023_lon, track_2023_lat, '-.', ...
                'Color', [cluster_colors(color_idx, :) 0.5], 'LineWidth', 2.5);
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
        if track_2023_lon(1)<230
            h_track = plot(track_2023_lon, track_2023_lat, '--', ...
                    'Color', [cluster_colors(2, :) 0.5], 'LineWidth', 2.5);
        else
        h_track = plot(track_2023_lon, track_2023_lat, '-', ...
             'Color', [0.2 0.2 0.2 0.2], 'LineWidth', 2.5);
        end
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
             'LineWidth', 10, 'LineStyle', '-');
        
        % Add to combined legend with region and pattern name
        combined_legend_handles(end+1) = h_cluster;
        if cluster_num <= length(pattern_names{region_idx})
            combined_legend_labels{end+1} = sprintf(pattern_names{region_idx}{cluster_num});
        else
            % combined_legend_labels{end+1} = sprintf('%s: Pattern %d', ...
            %     regions(region_idx).name, cluster_num);
            combined_legend_labels{end+1} = sprintf(cluster_num);
        end
    end
end
setmycontourfdetails_us(1); 
xticklabels([]);yticklabels([]); ylim([20 55]); xlim([225 300])
grid off;
my_subtitle('d) Storm Tracks in 2023 Winter: Pattern Type',24,225,55);

add_prec_key_region(lon_ens,lat_ens,prec_box);
% Add comprehensive legend for combined plot
lg = legend(combined_legend_handles, combined_legend_labels,'FontSize', 16);

lg.Box = "on";
lg.NumColumns = 2;
lg.Orientation = 'vertical';
lg.Position = [0.35 0.025 0.55 0.225];
%%
%%
% % Add additional information as text annotation
% if tracks_plotted
%     info_text = sprintf(['Solid lines: 2023 DJF storm tracks (%d classified)' newline ...
%          'Dashed lines: Representative pattern centers' newline ...
%          'Colors indicate storm track pattern type'], djf_2023_track_count);
% 
%     annotation('textbox', [0.52, 0.45, 0.46, 0.12], 'String', info_text, ...
%         'FontSize', 9, 'EdgeColor', 'black', 'BackgroundColor', 'white', ...
%         'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
% end


%% Summary statistics for merged regions
fprintf('\n=== Merged Regional Storm Track Analysis Summary ===\n');
fprintf('Total North America storms analyzed: %d\n', filtered_count);

if exist('merge_groups', 'var') && ~isempty(merge_groups)
    fprintf('Similarity threshold used: %.2f\n', similarity_threshold);
    fprintf('Original regions: %d → Merged regions: %d\n', num_regions, merged_count);
end

total_merged_storms = 0;
for merged_idx = 1:merged_count
    if merged_results(merged_idx).valid
        results = merged_results(merged_idx);
        merged_storms = length(results.valid_indices);
        total_merged_storms = total_merged_storms + merged_storms;
        
        fprintf('\n%s:\n', results.merged_region.name);
        
        if length(results.merged_region.component_regions) > 1
            fprintf('  [MERGED from: ');
            component_names = {};
            for comp_idx = 1:length(results.merged_region.component_regions)
                region_idx = results.merged_region.component_regions(comp_idx);
                component_names{comp_idx} = regions(region_idx).name;
            end
            fprintf('%s]\n', strjoin(component_names, ', '));
        end
        
        fprintf('  Storms: %d (%.1f%% of total)\n', merged_storms, ...
                100 * merged_storms / filtered_count);
        fprintf('  Patterns identified: %d\n', results.num_clusters);
        
        % Calculate cluster statistics
        cluster_counts = histcounts(results.cluster_idx, 1:results.num_clusters+1);
        fprintf('  Dominant pattern: %.1f%% of regional storms\n', ...
                100 * max(cluster_counts) / sum(cluster_counts));
    else
        fprintf('\n%s: Insufficient data\n', merged_regions(merged_idx).name);
    end
end

fprintf('\nNote: Some storms may pass through multiple regions\n');

%% Optional: Adjust similarity threshold and re-run
fprintf('\n=== Similarity Threshold Adjustment ===\n');
fprintf('Current threshold: %.2f\n', similarity_threshold);
fprintf('To merge more regions, decrease threshold (e.g., 0.7)\n');
fprintf('To merge fewer regions, increase threshold (e.g., 0.9)\n');
fprintf('To re-run with different threshold, change similarity_threshold variable and re-run clustering section\n');
%%
function add_prec_key_region(lon_ens,lat_ens,prec_box)
% plot([235 250 250 235 235], [40 40 48 48 40], 'k-', 'LineWidth', 2);
% plot([238 255 255 238 238], [39 39 25 25 39], 'k-', 'LineWidth', 2);
% plot([255 278 288 268 255], [31 31 40 40 31], 'k-', 'LineWidth', 2);
% plot([260 268 283 275 260], [31 31 40 40 31], 'k-', 'LineWidth', 2);
for k=1:size(prec_box,3)
    contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=2,EdgeColor=[0 0 0]);
        % contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=[0 0 0]);
        % contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([100 140 200]./255));
        % contour(lon_ens,lat_ens,prec_box(:,:,3)',LevelList=1,LineWidth=1.5,EdgeColor=([100 140 200]./255));
    % else
        % contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=([200 140 100]./255));
    % end
end
end