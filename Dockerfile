# 第一阶段：构建阶段
# 使用 Maven 镜像来编译和打包你的项目
FROM maven:3.8.6-openjdk-8 AS build

# 设置工作目录
WORKDIR /app

# 首先复制 pom.xml，这样可以利用 Docker 的缓存机制，只有依赖变更时才会重新下载
COPY pom.xml .
RUN mvn dependency:go-offline -B

# 复制项目源代码并执行打包命令
COPY src ./src
RUN mvn clean package -DskipTests

# 第二阶段：运行阶段
# 使用一个更轻量的 Tomcat 镜像来运行你的应用
FROM tomcat:8.5.79-jdk8-openjdk-slim

# 从构建阶段复制打包好的 WAR 文件到 Tomcat 的 webapps 目录，并重命名为 ROOT.war
# 这样，你的应用就能直接通过服务的根路径（/）来访问了
COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

# 暴露 Tomcat 默认的 8080 端口
EXPOSE 8080

# 容器启动时运行 Tomcat
CMD ["catalina.sh", "run"]