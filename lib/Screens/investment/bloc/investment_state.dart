part of 'investment_bloc.dart';

class InvestmentState {
  bool? isloading;
  StatusModel? statusModel;
  UnStakeModel? unStakeModel;
  NodeCheckModuleModel? nodeCheckModuleModel;
  NodeLogsModel? nodeLogsModel;
  NodeProfitLogModel? nodeProfitLogModel;
  BuyMasterNodeModel? buyMasterNodeModel;
  IbanGetCustomAccountsModel? ibanGetCustomAccountsModel;
  CdgDeviceListModel? cdgDeviceListModel;
  CdgAccountsModel? cdgAccountsModel;
  CdguDeviceListModel? cdguDeviceListModel;
  CdguAccountsModel? cdguAccountsModel;
  CdgDashboardModel? cdgDashboardModel;
  CdgProfitLogModel? cdgProfitLogModel;
  CdguProfitLogModel? cdguProfitLogModel;
  CdgQrCodeModel? cdgQrCodeModel;
  CdguQrCodeModel? cdguQrCodeModel;
  CdgStakeListModel? cdgStakeListModel;
  CdgStakeOverviewModel? cdgStakeOverviewModel;
  CloudMiningDashboardModel? cloudMiningDashboardModel;
  CloudMiningDeviceListModel? cloudMiningDeviceListModel;
  CloudMiningDevicePreviewModel? cloudMiningDevicePreviewModel;

  InvestmentState(
      {this.isloading,
      this.statusModel,
      this.nodeCheckModuleModel,
      this.nodeLogsModel,
      this.nodeProfitLogModel,
      this.buyMasterNodeModel,
      this.ibanGetCustomAccountsModel,
      this.cdgDeviceListModel,
      this.cdgAccountsModel,
      this.cdguDeviceListModel,
      this.cdguAccountsModel,
      this.cdgDashboardModel,
      this.cdgProfitLogModel,
      this.cdguProfitLogModel,
      this.cdgQrCodeModel,
      this.cdguQrCodeModel,
      this.cdgStakeListModel,
      this.cdgStakeOverviewModel,
      this.cloudMiningDashboardModel,
      this.cloudMiningDeviceListModel,
      this.cloudMiningDevicePreviewModel,
      this.unStakeModel});

  factory InvestmentState.init() {
    return InvestmentState(
        isloading: false,
        statusModel: StatusModel(message: '', status: 222),
        unStakeModel: UnStakeModel(message: '', status: 222),
        nodeCheckModuleModel: NodeCheckModuleModel(
          status: 222,
          isInvestment: 1,
          stakingProfit: "",
          enduserMasternodeProfit: "",
          period: "",
          wlMasternode: "",
          investmentProfit: "",
        ),
        nodeLogsModel: NodeLogsModel(
          status: 222,
          availableBalance: "",
          numberNode: 0,
          order: [],
        ),
        nodeProfitLogModel: NodeProfitLogModel(
          status: 222,
          orderId: "",
          totalPaid: "",
          logs: [],
        ),
        buyMasterNodeModel: BuyMasterNodeModel(
          status: 222,
          coin: "",
          totalPaymentDay: "",
          termsCondition: "",
          perDayProfit: "",
          dropList: [],
        ),
        ibanGetCustomAccountsModel:
            IbanGetCustomAccountsModel(status: 222, message: "", ibaninfo: []),
        cdgDeviceListModel: CdgDeviceListModel(
            status: 222, message: "", isCdg: 0, data: [], quantity: []),
        cdgAccountsModel:
            CdgAccountsModel(status: 222, message: "", cdgIbanInfo: []),
        cdguDeviceListModel: CdguDeviceListModel(
          status: 222, message: "", isCdg: 0, data: [], quantity: []),
        cdguAccountsModel:
            CdguAccountsModel(status: 222, message: "", accounts: []),
        cdgDashboardModel: CdgDashboardModel(
          status: 222,
          message: "",
          logo: "",
          price: "",
          usdBalance: "",
          balance: "",
          totalDevice: 0,
          totalOffline: 0,
          totalWorking: 0,
          convertBtn: 0,
          popupText: "",
          device: [],
          offline: [],
          working: [],
        ),
        cdgProfitLogModel: CdgProfitLogModel(
          status: 222,
          message: "",
          year: "",
          serialNumber: "",
          deviceStatus: "",
          totalEnduserProfit: "",
          onlinehour: [],
          rewards: [],
        ),
        cdguProfitLogModel: CdguProfitLogModel(
          status: 222,
          message: "",
          year: "",
          serialNumber: "",
          deviceStatus: "",
          totalEnduserProfit: "",
          logs: [],
        ),
        cdgQrCodeModel: CdgQrCodeModel(
          status: 222,
          message: "",
          cdgId: "",
          coin: "",
          activateFee: "",
        ),
        cdguQrCodeModel: CdguQrCodeModel(
          status: 222,
          message: "",
          cdguId: "",
          coin: "",
          activateFee: "",
        ),
        cdgStakeListModel: CdgStakeListModel(status: 222, message: "", cdg: []),
        cdgStakeOverviewModel: CdgStakeOverviewModel(
            status: 222,
            message: "",
            list: ListClass(),
            boostNote: "",
            pay1PercentageBoot: "",
            payBasedOnBasePrice: "",
            defaultPay: "",
            btnTitle: "",
            coin: "",
            cdgTitle: "",
            cdgBalance: ""),
        cloudMiningDashboardModel: CloudMiningDashboardModel(
          status: 222,
          message: "",
          btcAddress: "",
          btcBalance: "",
          btcImage: "",
          transactionUrl: "",
          totalActive: 0,
          totalInProcess: 0,
          activeOrderList: [],
          inprocessOrderList: [],
        ),
        cloudMiningDeviceListModel: CloudMiningDeviceListModel(
            status: 222,
            message: "",
            data: Data(
              btcPriceUsd: 0.000,
              electricityCostUsdPerKwh: 0.00,
              hashpriceUsdPerThDay: 0.00,
              machines: [],
            )),
        cloudMiningDevicePreviewModel: CloudMiningDevicePreviewModel(
          status: 222,
          message: "",
          machine: PreviewMachine(
              note: "",
              symbol: "",
              subTotalLabel: "",
              electricityLabel: "",
              btcPriceUsd: "",
              electricityCostUsdPerKwh: "",
              hashpriceUsdPerThDay: "",
              preview: DevicePreview(
                image: "",
                deviceId: "",
                model: "",
                dailyEnergyCostUsd: "0.000",
                dailyNetProfitUsd: "0.000",
                dailyRevenueUsd: "0.000",
                electricityCostPerKwh: "0.000",
                powerKw: "0.000",
                hashrateThS: "0.000",
                roiDays: "",
                monthlyEnergyCostUsd: "0.000",
                priceMachineUsd: "0.000",
                priceSetupUsd: "0.000",
                totalCostUsd: "0.000",
                totalPay: "0.000",
              )),
          payFrom: [],
          quantity: [],
        ));
  }

  InvestmentState update({
    bool? isloading,
    StatusModel? statusModel,
    NodeCheckModuleModel? nodeCheckModuleModel,
    NodeLogsModel? nodeLogsModel,
    NodeProfitLogModel? nodeProfitLogModel,
    BuyMasterNodeModel? buyMasterNodeModel,
    IbanGetCustomAccountsModel? ibanGetCustomAccountsModel,
    CdgDeviceListModel? cdgDeviceListModel,
    CdgAccountsModel? cdgAccountsModel,
    CdguDeviceListModel? cdguDeviceListModel,
    CdguAccountsModel? cdguAccountsModel,
    CdgDashboardModel? cdgDashboardModel,
    CdgProfitLogModel? cdgProfitLogModel,
    CdguProfitLogModel? cdguProfitLogModel,
    CdgQrCodeModel? cdgQrCodeModel,
    CdguQrCodeModel? cdguQrCodeModel,
    CdgStakeListModel? cdgStakeListModel,
    CdgStakeOverviewModel? cdgStakeOverviewModel,
    UnStakeModel? unStakeModel,
    CloudMiningDashboardModel? cloudMiningDashboardModel,
    CloudMiningDeviceListModel? cloudMiningDeviceListModel,
    CloudMiningDevicePreviewModel? cloudMiningDevicePreviewModel,
  }) {
    return InvestmentState(
      isloading: isloading,
      statusModel: statusModel ?? this.statusModel,
      nodeCheckModuleModel: nodeCheckModuleModel ?? this.nodeCheckModuleModel,
      nodeLogsModel: nodeLogsModel ?? this.nodeLogsModel,
      nodeProfitLogModel: nodeProfitLogModel ?? this.nodeProfitLogModel,
      buyMasterNodeModel: buyMasterNodeModel ?? this.buyMasterNodeModel,
      ibanGetCustomAccountsModel:
          ibanGetCustomAccountsModel ?? this.ibanGetCustomAccountsModel,
      cdgDeviceListModel: cdgDeviceListModel ?? this.cdgDeviceListModel,
      cdgAccountsModel: cdgAccountsModel ?? this.cdgAccountsModel,
      cdguDeviceListModel: cdguDeviceListModel ?? this.cdguDeviceListModel,
      cdguAccountsModel: cdguAccountsModel ?? this.cdguAccountsModel,
      cdgDashboardModel: cdgDashboardModel ?? this.cdgDashboardModel,
      cdgProfitLogModel: cdgProfitLogModel ?? this.cdgProfitLogModel,
      cdguProfitLogModel: cdguProfitLogModel ?? this.cdguProfitLogModel,
      cdgQrCodeModel: cdgQrCodeModel ?? this.cdgQrCodeModel,
      cdguQrCodeModel: cdguQrCodeModel ?? this.cdguQrCodeModel,
      cdgStakeListModel: cdgStakeListModel ?? this.cdgStakeListModel,
      cdgStakeOverviewModel:
          cdgStakeOverviewModel ?? this.cdgStakeOverviewModel,
      unStakeModel: unStakeModel ?? this.unStakeModel,
      cloudMiningDashboardModel:
          cloudMiningDashboardModel ?? this.cloudMiningDashboardModel,
      cloudMiningDeviceListModel:
          cloudMiningDeviceListModel ?? this.cloudMiningDeviceListModel,
      cloudMiningDevicePreviewModel:
          cloudMiningDevicePreviewModel ?? this.cloudMiningDevicePreviewModel,
    );
  }
}
