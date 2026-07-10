class BlockchainGatewayService {

  Future<bool> sendProductToBlockchain() async {

    // Later this will call your Node.js API,
    // which will invoke Hyperledger Fabric.

    await Future.delayed(const Duration(seconds: 1));

    return true;
  }

  Future<bool> verifyProduct() async {

    await Future.delayed(const Duration(seconds: 1));

    return true;
  }

}