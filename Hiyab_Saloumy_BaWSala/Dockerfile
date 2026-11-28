FROM swipl:stable
WORKDIR /app
COPY Hiyab_Saloumy_BaWSala/base_connaissances.pl Hiyab_Saloumy_BaWSala/moteur_orientation.pl Hiyab_Saloumy_BaWSala/serveur.pl ./
COPY Hiyab_Saloumy_BaWSala/web ./web
ENV PORT=8080
EXPOSE 8080
CMD ["swipl", "-s", "serveur.pl", "-g", "demarrer_prod", "-t", "halt"]
