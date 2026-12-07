library(MASS)

shunts=c('100', '90', '75', '60', '50', '25', '0')

pdf('dNPP_vs_dP_and_dZ.pdf')
for (sh in shunts){
  dP=readRDS(paste('delta_Total_P_virus_shunt-',sh,'_ref_no_virus.rds', sep=''))
  dZ=readRDS(paste('delta_Zooplankton_virus_shunt-',sh,'_ref_no_virus.rds', sep=''))
  ref=readRDS(paste('delta_NPP_virus_shunt-',sh,'_ref_no_virus.rds', sep=''))
  
  amx=max(abs(ref), na.rm=T)
  amy=max(abs(dP), na.rm=T)
  plot(ref, dP, xlab='delta_NPP', ylab='delta_P', col='gray', main=sh, pch=19, xlim=c(-amx, amx), ylim=c(-amy, amy))
  abline(h=0)
  abline(v=0)
  sel=!is.na(ref) & !is.na(dP) 
  dens <- kde2d(ref[sel], dP[sel], n = 100)
  
  p_up=sum(ref[sel]>0 & dP[sel]>0)*100/(sum(sel))
  p_n_and_up=sum(ref[sel]>0 & dP[sel]<0)*100/(sum(sel))
  p_n_and_n=sum(ref[sel]<0 & dP[sel]<0)*100/(sum(sel))
  text(x=c(amx/2, amx/2, -amx/2), y=c(amy/2, -amy/2, -amy/2), paste(round(c(p_up, p_n_and_up, p_n_and_n),1), '%', sep='' ))
  
  contour(dens, 
          col = "black", lwd = 1.5,
          nlevels = 10, add = TRUE)
  
  
  amx=max(abs(ref), na.rm=T)
  amy=max(abs(dZ), na.rm=T)
  plot(ref, dZ, xlab='delta_NPP', ylab='delta_Z', col='gray', main=sh, pch=19, xlim=c(-amx, amx), ylim=c(-amy, amy))
  sel=!is.na(ref) & !is.na(dP) 
  dens <- kde2d(ref[sel], dZ[sel], n = 100)
  
  p_up=sum(ref[sel]>0 & dZ[sel]>0)*100/(sum(sel))
  p_n_and_up=sum(ref[sel]>0 & dZ[sel]<0)*100/(sum(sel))
  p_n_and_n=sum(ref[sel]<0 & dZ[sel]<0)*100/(sum(sel))
  
  text(x=c(amx/2, amx/2, -amx/2), y=c(amy/2, -amy/2, -amy/2), paste(round(c(p_up, p_n_and_up, p_n_and_n),1), '%', sep='' ))
  
  contour(dens,
          col = "black", lwd = 1.5,
          nlevels = 10, add = TRUE)
  abline(h=0)
  abline(v=0)
}
dev.off()
