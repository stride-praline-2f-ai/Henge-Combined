import Foundation
import Network

@main struct RemoteTests {
    static func main() throws {
        let pair = HRPair()
        precondition(pair.secret.count == 16 && HRPair(pair.code)?.secret == pair.secret)
        precondition(HRPair("123") == nil && HRPair.tailnet("100.64.0.1") && !HRPair.tailnet("1.1.1.1"))
        let a = HRHello(), b = HRHello()
        var host = try HRCipher(host:true,pair:pair,local:a,peer:b.bytes)
        var client = try HRCipher(host:false,pair:pair,local:b,peer:a.bytes)
        var wrong = try HRCipher(host:false,pair:HRPair(),local:b,peer:a.bytes)
        let payload = Data(repeating:77,count:131072)
        let body = Data(try host.seal(.video,payload).dropFirst(4))
        var tamper = body
        tamper[0] ^= 1
        precondition((try? client.open(tamper)) == nil && (try? wrong.open(body)) == nil)
        let result = try client.open(body)
        precondition(result.0 == .video && result.1 == payload)
        precondition((try? client.open(body)) == nil && (try? host.open(body)) == nil)
        let key = HRInput(.key,4,1)
        let input = try host.open(Data(try client.seal(.input,key.packet).dropFirst(4)))
        precondition(HRInput(input.1) == key && HRInput(Data()) == nil)
        precondition(HRInput(HRInput(.key,1000,1).packet) == nil)
        precondition(HRInput(HRInput(.move,Int32.min,0).packet) == nil)
        let size=CGSize(width:400,height:800)
        precondition(HRInput.point(.zero,in:size,aspect:2,buttons:0) == nil)
        precondition(HRInput.point(CGPoint(x:200,y:400),in:size,aspect:2,buttons:0) == HRInput(.absolute,16384,16384))
        precondition(HRInput.point(CGPoint(x:400,y:500),in:size,aspect:2,buttons:1) == HRInput(.absolute,32767,32767,1))
        print("Remote protocol: identity, tamper, replay, bounds and letterbox tests passed")
        let listener = try NWListener(using:HRLink.parameters(wifi:false))
        var server: HRLink?, viewer: HRLink?
        listener.newConnectionHandler = { connection in
            let s = HRLink(connection,host:true,pair:pair)
            server=s
            s.onReceive = { kind,body in
                if kind == .ready { server?.send(.video,payload) }
                if kind == .input {
                    precondition(HRInput(body) == key)
                    print("Remote loopback: authenticated frame and input round trip passed")
                    exit(0)
                }
            }
            s.start()
        }
        listener.stateUpdateHandler = { state in
            if case .ready = state, let port=listener.port {
                let link = HRLink(NWConnection(host:"127.0.0.1",port:port,using:HRLink.parameters(wifi:false)),host:false,pair:pair)
                viewer=link
                link.onReceive = { kind,body in
                    if kind == .video {
                        precondition(body==payload)
                        viewer?.send(.input,key.packet)
                    }
                }
                link.start()
            }
        }
        listener.start(queue:.main)
        DispatchQueue.main.asyncAfter(deadline:.now()+15){ fatalError("loopback timeout") }
        dispatchMain()
    }
}
