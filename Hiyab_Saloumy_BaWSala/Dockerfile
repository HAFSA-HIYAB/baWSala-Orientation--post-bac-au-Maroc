FROM swipl:stable
WORKDIR /app
COPY base_connaissances.pl moteur_orientation.pl serveur.pl ./
COPY web ./web
ENV PORT=8080
EXPOSE 8080
CMD ["swipl", "-s", "serveur.pl", "-g", "demarrer_prod", "-t", "halt"]
