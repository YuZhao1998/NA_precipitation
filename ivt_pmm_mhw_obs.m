%%
era5_dir = 'E:\Reanaylsis\DATA\ERA5\pre_processing_prec_data\';
plot_dir = 'D:\Research\manuscripts\MHW prec impact in US\code\processed_prec_related_data\';

% load([era5_dir 'prec_djf_anom.mat']);
% load([era5_dir 'z200_djf_anom.mat']);
% load([era5_dir 'u200_djf_anom.mat']);
% load([era5_dir 'eke200_djf_anom.mat']);
% load([era5_dir 'ivt_djf_anom.mat']);

load([plot_dir 'data_2023.mat']);
load([plot_dir 'composites.mat']);
load([plot_dir 'confidence.mat']);
load([plot_dir 'climatology.mat']);
load([plot_dir 'utils.mat']);
% load([plot_dir '']);
%%
figure(2);
% set(gcf,'Position',[50 1200 1200 650]);
clf;
tiledlayout(2,3,'TileSpacing','compact','Padding','tight');

sfactor = 2e-1;
ax16 = nexttile(1,[1 1]);
contourf(lon_era,lat_era,-movmean_2d(ivt_djf_23win,5)',LevelList=-2e-4:0.5e-5:2e-4,LineStyle='none');clim([-.25e-4 .25e-4]);
hold on; quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_djf_23win(1:10:end,1:10:end),10)'*sfactor, ...
    movmean_2d(vq_djf_23win(1:10:end,1:10:end),10)'*sfactor,'k','AutoScale','off')
setmycontourfdetails_us(0);   grid off;
% add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]); % xlim([225 260]);
my_subtitle("a) Moisture transport 2023 Winter",18,225,55);
cb = colorbar('southoutside'); cb.TickLength=0; cb.FontSize=8;
yticklabels({'','','',' '});
patch([225 238 238 225],[20 20 25 25],'w')
quiver(228.5,21.0,1*sfactor*25,0,'k','AutoScale','off','MaxHeadSize',10)
text(225.5,23.5,'25 kg m^{-1}s^{-1}','FontSize',8)

sfactor = 5e-1;
ax17 = nexttile(2,[1 1]);
contourf(lon_era,lat_era,-movmean_2d(ivt_comp_cti_djf,5)',LevelList=-1e-4:0.25e-5:1e-4,LineStyle='none');clim([-.25e-4 .25e-4]);
hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_cti_djf(1:4:end,1:4:end))
quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_comp_cti_djf(1:10:end,1:10:end),10)'*sfactor, ...
    movmean_2d(vq_comp_cti_djf(1:10:end,1:10:end),10)'*sfactor,'k','AutoScale','off')
setmycontourfdetails_us(0);   grid off; % xlim([225 260]);
xticklabels([]);yticklabels([]);% add_prec_key_region;
my_subtitle("b) Moisture transport comp. El Niño",18,225,55);
cb = colorbar('southoutside'); cb.TickLength=0; cb.FontSize=8;
patch([225 238 238 225],[20 20 25 25],'w')
quiver(228.5,21.0,1*sfactor*10,0,'k','AutoScale','off','MaxHeadSize',10)
text(225.5,23.5,'10 kg m^{-1}s^{-1}','FontSize',8)

ax18 = nexttile(4,[1 1]);
contourf(lon_era,lat_era,-(movmean_2d(ivt_djf_23win-ivt_comp_cti_djf,5))',LevelList=-2e-4:0.5e-5:2e-4,LineStyle='none');clim([-.25e-4 .25e-4]);
hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_cti_djf(1:4:end,1:4:end))
quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_djf_23win(1:10:end,1:10:end)-uq_comp_cti_djf(1:10:end,1:10:end),10)'*sfactor, ...
    movmean_2d(vq_djf_23win(1:10:end,1:10:end)-vq_comp_cti_djf(1:10:end,1:10:end),10)'*sfactor,'k','AutoScale','off')
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]); % xlim([225 260]);
my_subtitle("c) Moisture transport deviation (a - b)",18,225,55);
cb = colorbar('southoutside'); cb.TickLength=0; cb.FontSize=8;
patch([225 238 238 225],[20 20 25 25],'w')
quiver(228.5,21.0,1*sfactor*10,0,'k','AutoScale','off','MaxHeadSize',10)
text(225.5,23.5,'10 kg m^{-1}s^{-1}','FontSize',8)

ax19 = nexttile(5,[1 1]);
contourf(lon_era,lat_era,-movmean_2d(ivt_comp_pmm_djf,5)',LevelList=-1e-4:0.1e-5:1e-4,LineStyle='none');clim([-.1e-4 .1e-4]);
hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_pmm_djf(1:4:end,1:4:end))
quiver(lon_era(1:10:end),lat_era(1:10:end),circshift(movmean_2d(uq_comp_pmm_djf(1:10:end,1:10:end),10),-5,2)'*sfactor, ...
    circshift(movmean_2d(vq_comp_pmm_djf(1:10:end,1:10:end),10),-5,2)'*sfactor,'k','AutoScale','off')
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
xticklabels([]);yticklabels([]); % xlim([225 260]);
my_subtitle("d) Moisture transport comp. PMM",18,225,55);
cb = colorbar('southoutside'); cb.TickLength=0; cb.FontSize=8;
patch([225 238 238 225],[20 20 25 25],'w')
quiver(228.5,21.0,1*sfactor*10,0,'k','AutoScale','off','MaxHeadSize',10)
text(225.5,23.5,'10 kg m^{-1}s^{-1}','FontSize',8)

ax20 = nexttile(6,[1 1]);
contourf(lon_era,lat_era,-movmean_2d(ivt_comp_mhw_djf,5)',LevelList=-1e-4:0.1e-5:1e-4,LineStyle='none');clim([-.1e-4 .1e-4]);
hold on; my_overlap_95thdots(lon_era(1:4:end),lat_era(1:4:end),ivt_ci_mhw_djf(1:4:end,1:4:end))
q = quiver(lon_era(1:10:end),lat_era(1:10:end),movmean_2d(uq_comp_mhw_djf(1:10:end,1:10:end),10)'*sfactor, ...
    movmean_2d(vq_comp_mhw_djf(1:10:end,1:10:end),10)'*sfactor,'k','AutoScale','off');
setmycontourfdetails_us(0);   grid off;
add_prec_key_region(lon_ens,lat_ens,prec_box);
yticklabels([]);xticklabels([]);
patch([225 238 238 225],[20 20 25 25],'w')
quiver(228.5,21.0,1*sfactor*10,0,'k','AutoScale','off','MaxHeadSize',10)
text(225.5,23.5,'10 kg m^{-1}s^{-1}','FontSize',8)
my_subtitle("e) Moisture transport comp. MHW",18,225,55);
cb = colorbar('southoutside'); cb.TickLength=0; cb.FontSize=8;

setMyColormap('MPL_BrBG',21);

%%
function add_prec_key_region(lon_ens,lat_ens,prec_box)
% plot([235 250 250 235 235], [40 40 48 48 40], 'k-', 'LineWidth', 2);
% plot([238 255 255 238 238], [39 39 25 25 39], 'k-', 'LineWidth', 2);
% plot([255 278 288 268 255], [31 31 40 40 31], 'k-', 'LineWidth', 2);
% plot([260 268 283 275 260], [31 31 40 40 31], 'k-', 'LineWidth', 2);
    for k=1:size(prec_box,3)
        contour(lon_ens,lat_ens,prec_box(:,:,k)',LevelList=1,LineWidth=1.5,EdgeColor=[0 0 0]);
    end
end
