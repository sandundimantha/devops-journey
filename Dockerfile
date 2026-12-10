FROM node:20-alpine
WORKDIR /user/src/app
COPY package.json package-lock.json ./
RUN npm install --only=production
COPY . .
EXPOSE 8080
CMD ["npm", "start"]