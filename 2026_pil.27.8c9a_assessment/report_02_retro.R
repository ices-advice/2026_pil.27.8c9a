# Script information ------------------------------------------------------

# generate the tabs & figs for the report for pil.27.8c9a 

# Authors: Laura Wise (lwise@ipma.pt)
# Date: 2026/11/23

# Load packages -----------------------------------------------------------

library(tidyverse)
library(icesAdvice)



# Load data ---------------------------------------------------------------

load("./output/retro/retrospective.RData")

rec <- bind_rows(retroSummary$recruits%>%mutate(variable = 'rec'),
                 retroSummary$recruitsSD%>%mutate(variable = 'rec sd'),
                 retroSummary$recruitsLower%>%mutate(variable = 'rec lower'),
                 retroSummary$recruitsUpper%>%mutate(variable = 'rec upper'))%>%
  filter(Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1]))%>%
  select(-'Label')%>%
  pivot_longer(cols = 1:6, names_to = 'peel')%>%
  pivot_wider(names_from = variable)%>%
  mutate(cv = `rec sd`/rec)%>%
  pivot_longer(-c(Yr, peel)) %>%
  mutate(value = case_when(Yr > as.integer(peel) ~ NA_real_, TRUE ~ value)) %>%
  pivot_wider()

bio <- bind_rows(retroSummary$SmryBio%>%mutate(variable = 'bio'),
                 retroSummary$SpawnBioSD%>%mutate(variable = 'bio sd'))%>%
  filter(Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1]))%>%
  select(-'Label')%>%
  pivot_longer(cols = 1:6, names_to = 'peel')%>%
  pivot_wider(names_from = variable)%>%
  mutate('bio lower' = bio - qnorm(0.975) * `bio sd`,
         'bio upper' = bio + qnorm(0.975) * `bio sd`,
         cv = `bio sd`/bio)%>%
  pivot_longer(-c(Yr, peel)) %>%
  mutate(value = case_when(Yr > as.integer(peel) ~ NA_real_, TRUE ~ value)) %>%
  pivot_wider()

# Retrospective plot

ggplot(bio, aes(x=Yr, y=bio/1000000,fill=peel))+
  geom_ribbon(aes(ymin = `bio lower`/1000000, ymax = `bio upper`/1000000), alpha=0.1,show.legend = F) +
  geom_line(size=1.2,aes(col=peel))+
  #theme_ipsum()+
  theme(axis.text=element_text(size=14),
        axis.title=element_text(size=14),
        legend.text=element_text(size=14))+
  labs(y="Biomass 1+, million tonnes",colour="Retro")
ggsave("report/retro/retroBio.png",width = 12,height = 8)


ggplot(rec, aes(x=Yr, y=rec/1000000,fill=peel))+
  geom_ribbon(aes(ymin = `rec lower`/1000000, ymax = `rec upper`/1000000), alpha=0.1,show.legend = F) +
  geom_line(size=1.2,aes(col=peel))+
  #theme_ipsum()+
  theme(axis.text=element_text(size=14),
        axis.title=element_text(size=14),
        legend.text=element_text(size=14))+
  labs(y="Age 0 recruits, billions",colour="Retro")
ggsave("report/retro/retroRecruits.png",width = 12,height = 8)

ggplot(subset(Fbar.all,param=="f bar"), aes(x=Year, y=Value,fill=as.factor(retro_run)))+
  geom_ribbon(aes(ymin = Lower, ymax = Upper), alpha=0.1,show.legend = F) +
  geom_line(size=1.2,aes(col=as.factor(retro_run)))+
  #theme_ipsum()+
  theme(axis.text=element_text(size=14),
        axis.title=element_text(size=14),
        legend.text=element_text(size=14))+
  labs(y=latex2exp::TeX('$Fbar_{2-5}$'),colour="Retro")
ggsave("report/retro/retroFbar.png",width = 12,height = 8)
  
# End of script -----------------------------------------------------------

rm(list = ls())


