library(MASS)
library(raster)

shunts=c('100', '90', '75', '60', '50', '25', '0')

colos=c('navyblue', "chocolate", 'sandybrown', 'grey')
lt=readRDS('lat.rds')
lt_mat <- matrix(rep(lt, each = 360), nrow = 360, ncol = 160)

pdf('dNPP_vs_dP_and_dZ_cols_olig_regions.pdf')
for (sh in shunts){
  dP=readRDS(paste('delta_Total_P_virus_shunt-',sh,'_100m_ref_no_virus.rds', sep=''))
  dZ=readRDS(paste('delta_Zooplankton_virus_shunt-',sh,'_100m_ref_no_virus.rds', sep=''))
  ref=readRDS(paste('delta_NPP_virus_shunt-',sh,'_100m_ref_no_virus.rds', sep=''))
  
  dat=readRDS(paste('data_3D_darwin_10th_year_average_0_ind_no_virus.rds', sep=''))
  chl=dat$chl
  
  amx=max(abs(ref), na.rm=T)
  amy=max(abs(dP), na.rm=T)
  sel=!is.na(ref) & !is.na(dP) 
  dens <- kde2d(ref[sel], dP[sel], n = 100)
  
  z <- fields::interp.surface(
    list(x = dens$x, y = dens$y, z = dens$z),
    cbind(ref[sel], dP[sel])
  )
  
  # Colour matrix: same dimensions as chl (160 x 360)
  cols_mat <- matrix("navyblue", nrow = nrow(chl), ncol = ncol(chl))
  
  cols_mat[chl < 0.1 & chl >= 0.05] <- "chocolate"
  cols_mat[chl < 0.05] <- "sandybrown"
  
  # Override with grey at latitudes > 40° or < -40°
  cols_mat[abs(lt_mat) > 40] <- "grey"
  cols_mat[is.na(dP)] =NA
  
  # Match orientation of ref and dP (360 x 160)
  cols_vec <- as.vector(cols_mat)
  cols_vec =cols_vec[!is.na(cols_vec)]
  
  # Scale density to alpha (0–1)
  alpha <- 0.02 + 0.9 * (z - min(z, na.rm=TRUE)) /
    (max(z, na.rm=TRUE) - min(z, na.rm=TRUE))
  

  cols <- mapply(
    adjustcolor,
    col = cols_vec,
    alpha.f = pmin(1, pmax(0, alpha)),
    USE.NAMES = FALSE
  )
  set.seed(1)
  
  refi=ref[sel]
  dPi=dP[sel]
  ord <- sample(which(sel))
  
  plot(refi[ord], dPi[ord], xlab='delta_NPP', ylab='delta_P', col=cols[ord], main=sh, pch=19, xlim=c(-amx, amx), ylim=c(-amy, amy), xaxt='n', yaxt='n')
  box(lwd = 2)
  axis(1, lwd.ticks = 2, cex.axis = 2)
  axis(2, lwd.ticks = 2, cex.axis = 2)
  abline(h=0)
  abline(v=0)
  
  
  p_up=sum(ref[sel]>0 & dP[sel]>0)*100/(sum(sel))
  p_n_and_up=sum(ref[sel]>0 & dP[sel]<0)*100/(sum(sel))
  p_n_and_n=sum(ref[sel]<0 & dP[sel]<0)*100/(sum(sel))
  text(x=c(amx/2, amx/2, -amx/2), y=c(amy/2, -amy/2, -amy/2), paste(round(c(p_up, p_n_and_up, p_n_and_n),1), '%', sep='' ), cex=2)
  
  contour(dens, 
          col = "black", lwd = 2,
          nlevels = 10, add = TRUE)
  
  
  amx=max(abs(ref), na.rm=T)
  amy=max(abs(dZ), na.rm=T)
  sel=!is.na(ref) & !is.na(dP) 
  dens <- kde2d(ref[sel], dZ[sel], n = 100)
  
  z <- fields::interp.surface(
    list(x = dens$x, y = dens$y, z = dens$z),
    cbind(ref[sel], dZ[sel])
  )
  
  # Scale density to alpha (0–1)
  alpha <- 0.02 + 0.9 * (z - min(z, na.rm=TRUE)) /
    (max(z, na.rm=TRUE) - min(z, na.rm=TRUE))
  
  cols <- mapply(
    adjustcolor,
    col = cols_vec,
    alpha.f = pmin(1, pmax(0, alpha)),
    USE.NAMES = FALSE
  )
  
  dZi=dZ[sel]
  
  plot(refi[ord], dZi[ord], xlab='delta_NPP', ylab='delta_Z', col=cols[ord], main=sh, pch=19, xlim=c(-amx, amx), ylim=c(-amy, amy), xaxt='n', yaxt='n')
  box(lwd = 2)
  axis(1, lwd.ticks = 2, cex.axis = 2)
  axis(2, lwd.ticks = 2, cex.axis = 2)
  sel=!is.na(ref) & !is.na(dP) 
  dens <- kde2d(ref[sel], dZ[sel], n = 100)
  
  p_up=sum(ref[sel]>0 & dZ[sel]>0)*100/(sum(sel))
  p_n_and_up=sum(ref[sel]>0 & dZ[sel]<0)*100/(sum(sel))
  p_n_and_n=sum(ref[sel]<0 & dZ[sel]<0)*100/(sum(sel))
  
  text(x=c(amx/2, amx/2, -amx/2), y=c(amy/2, -amy/2, -amy/2), paste(round(c(p_up, p_n_and_up, p_n_and_n),1), '%', sep='' ), cex=2)
  
  contour(dens,
          col = "black", lwd = 2,
          nlevels = 10, add = TRUE)
  abline(h=0)
  abline(v=0)
}
dev.off()
