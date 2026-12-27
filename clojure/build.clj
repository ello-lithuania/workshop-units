(ns build
  (:require [clojure.tools.build.api :as b]
            [deps-deploy.deps-deploy :as dd]))

(def lib 'net.clojars.ellolt/workshop-units)
(def version "1.0.0")
(def class-dir "target/classes")
(def jar-file (format "target/%s-%s.jar" (name lib) version))

(defn jar [_]
  (b/delete {:path "target"})
  (b/write-pom {:class-dir class-dir
                :lib lib
                :version version
                :basis (b/create-basis {:project "deps.edn"})
                :src-dirs ["src"]
                :scm {:url "https://github.com/ello-lithuania/workshop-units"
                      :connection "scm:git:https://github.com/ello-lithuania/workshop-units.git"
                      :tag (str "clojure-v" version)}
                :pom-data [[:description "Workshop unit conversions: torque, pressure, air flow, power, mass, length and inch fractions"]
                           [:url "https://dirbtuvems.lt/"]
                           [:licenses [:license [:name "MIT"] [:url "https://opensource.org/license/mit"]]]
                           [:developers [:developer [:name "Justas Arbatauskis"]]]
                           [:organization [:name "dirbtuvems.lt"] [:url "https://dirbtuvems.lt/"]]]})
  (b/copy-dir {:src-dirs ["src"] :target-dir class-dir})
  (b/copy-file {:src "LICENSE" :target (str class-dir "/META-INF/LICENSE")})
  (b/jar {:class-dir class-dir :jar-file jar-file}))

(defn deploy [_]
  (jar nil)
  (dd/deploy {:installer :remote
              :artifact (b/resolve-path jar-file)
              :pom-file (b/pom-path {:lib lib :class-dir class-dir})}))
