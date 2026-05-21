class ResourceClient
  def initialize
  end

  def api_link_request
    puts "API連携処理を開始"
    @scope = "read_only"
  end
end

class ServiceClient
    def initialize(resource_server, keycloak)
      @service_id =""
      @service_secret = ""
      @url = "service.sample.com"
      @resource_server = resource_server
      @keycloak = keycloak
      @cookie = Hash.new # 追加
    end

    def url
      @url
    end

    def recv_service_id_and_secret(_service_id,_service_secret)
      @service_id = _service_id
      @service_secret = _service_secret
    end
    def api_link_request
      puts "API連携処理を開始"
      scope = "read_only"
      @keycloak.client_auth(@service_id,@service_secret,scope)
    end

    def set_jws_to_cookie(jws)
      @cookie[:jws] = jws
    end

    def request_to_resource_server
      @resource_server.api(@cookie[:jws])
    end
end

class MiniKeycloak
   def initialize
     @service_map = Hash.new
   end

   def register_service(service_client)
     service_id = "service_id_1"
     service_secret = "service_secret_1"
     @service_client = service_client
     service_client.recv_service_id_and_secret(service_id,service_secret)
     _regiter_service_to_hash(service_id,service_secret, service_client.url)
   end

   def client_auth(_service_id,_service_secret,scope)
     # この前にまずuser認証をしないと...
     # ここでuserとの依存があるならリダイレクトも実装した方がいいのか。
     auth_service_secret = @service_map[_service_id][:service_secret]
     unless auth_service_secret == _service_secret
       puts "auth_error..."
     else
       puts "auth success!"  
       # 成功したらJWStokenというJWTを含むトークンを返す。
       jws = "demo_jws"
       @service_client.set_jws_to_cookie(jws)
     end
   end

   private 

   def _regiter_service_to_hash(_service_id, _service_secret, _service_url)
     @service_map[_service_id] = { service_secret: _service_secret,service_url: _service_url}
   end
end

class ResourceServer
  def api(jws)    
    unless jws
      puts "auth jws error in resource_server"
    else
      puts "success resource_server access!!"
    end
  end
end

resource_server = ResourceServer.new
keycloak = MiniKeycloak.new
service_client = ServiceClient.new(resource_server,keycloak) # 認証サーバを登録
keycloak.register_service(service_client) # 認証サーバにも登録
service_client.api_link_request
service_client.request_to_resource_server

